import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/word_timing.dart';
import '../models/tape_model.dart';

class WordAnalysisService {
  Future<File> _getCacheFile(String tapeId) async {
    final docDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${docDir.path}/word_analyses');
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    // Sanitize filename
    final safeId = tapeId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File('${cacheDir.path}/$safeId.json');
  }

  Future<WordAnalysisData?> loadCachedAnalysis(String tapeId) async {
    try {
      final file = await _getCacheFile(tapeId);
      if (await file.exists()) {
        final content = await file.readAsString();
        final map = jsonDecode(content) as Map<String, dynamic>;
        return WordAnalysisData.fromJson(map);
      }
    } catch (e) {
      debugPrint('loadCachedAnalysis error: $e');
    }
    return null;
  }

  Future<void> saveCachedAnalysis(String tapeId, WordAnalysisData data) async {
    try {
      final file = await _getCacheFile(tapeId);
      await file.writeAsString(jsonEncode(data.toJson()));
    } catch (e) {
      debugPrint('saveCachedAnalysis error: $e');
    }
  }

  Future<bool> checkHealth(String backendUrl) async {
    try {
      final uri = Uri.parse('$backendUrl/health');
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return data['status'] == 'ok';
      }
    } catch (e) {
      debugPrint('checkHealth error: $e');
    }
    return false;
  }

  Future<String> submitAudioForAnalysis(String backendUrl, TapeModel tape) async {
    final uri = Uri.parse('$backendUrl/v1/word-analyses');
    final request = http.MultipartRequest('POST', uri);

    if (tape.isAsset) {
      final bytes = await rootBundle.load(tape.filePath);
      final list = bytes.buffer.asUint8List();
      request.files.add(
        http.MultipartFile.fromBytes(
          'audio',
          list,
          filename: 'sample_lesson.mp3',
        ),
      );
    } else {
      final file = File(tape.filePath);
      if (!await file.exists()) {
        throw Exception('MP3 파일이 기기에 존재하지 않습니다.');
      }
      request.files.add(
        await http.MultipartFile.fromPath(
          'audio',
          file.path,
          filename: file.uri.pathSegments.last,
        ),
      );
    }

    final streamedResponse = await request.send().timeout(const Duration(seconds: 30));
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 202) {
      final data = jsonDecode(response.body);
      return data['jobId'] as String;
    } else {
      final err = jsonDecode(response.body);
      throw Exception(err['detail'] ?? '분석 요청에 실패했습니다 (코드 ${response.statusCode})');
    }
  }

  Future<WordAnalysisData?> pollJob(
    String backendUrl,
    String jobId, {
    Duration pollInterval = const Duration(milliseconds: 1000),
    Duration timeout = const Duration(minutes: 5),
  }) async {
    final stopwatch = Stopwatch()..start();
    final uri = Uri.parse('$backendUrl/v1/word-analyses/$jobId');

    while (stopwatch.elapsed < timeout) {
      try {
        final res = await http.get(uri).timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final statusStr = data['status'] as String?;

          if (statusStr == 'completed') {
            return WordAnalysisData.fromJson(data);
          } else if (statusStr == 'failed') {
            throw Exception(data['error'] ?? 'STT 단어 분리 분석에 실패했습니다.');
          }
        } else {
          throw Exception('작업 조회 실패 (코드 ${res.statusCode})');
        }
      } catch (e) {
        if (e is Exception && e.toString().contains('실패했습니다')) {
          rethrow;
        }
        debugPrint('pollJob transient error: $e');
      }

      await Future.delayed(pollInterval);
    }

    throw TimeoutException('분석 시간이 초과되었습니다.');
  }
}
