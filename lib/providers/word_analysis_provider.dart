import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/word_timing.dart';
import '../models/tape_model.dart';
import '../services/word_analysis_service.dart';
import 'service_providers.dart';
import 'settings_provider.dart';

class WordAnalysisState {
  final WordAnalysisStatus status;
  final WordAnalysisData? data;
  final String? currentTapeId;
  final String? errorMessage;
  final bool isWordMode;
  final int currentWordIndex;

  const WordAnalysisState({
    this.status = WordAnalysisStatus.none,
    this.data,
    this.currentTapeId,
    this.errorMessage,
    this.isWordMode = false,
    this.currentWordIndex = 0,
  });

  bool get isAnalyzing =>
      status == WordAnalysisStatus.uploading || status == WordAnalysisStatus.processing;

  bool get isAnalyzed => status == WordAnalysisStatus.completed && data != null && data!.words.isNotEmpty;

  int get totalWords => data?.words.length ?? 0;

  WordTiming? get currentWord {
    if (!isAnalyzed || currentWordIndex < 0 || currentWordIndex >= totalWords) {
      return null;
    }
    return data!.words[currentWordIndex];
  }

  WordAnalysisState copyWith({
    WordAnalysisStatus? status,
    WordAnalysisData? data,
    String? currentTapeId,
    String? errorMessage,
    bool? isWordMode,
    int? currentWordIndex,
    bool clearData = false,
    bool clearError = false,
  }) {
    return WordAnalysisState(
      status: status ?? this.status,
      data: clearData ? null : (data ?? this.data),
      currentTapeId: currentTapeId ?? this.currentTapeId,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isWordMode: isWordMode ?? this.isWordMode,
      currentWordIndex: currentWordIndex ?? this.currentWordIndex,
    );
  }
}

class WordAnalysisNotifier extends StateNotifier<WordAnalysisState> {
  final WordAnalysisService _service;
  final Ref _ref;

  WordAnalysisNotifier(this._service, this._ref) : super(const WordAnalysisState());

  Future<void> loadForTape(TapeModel tape) async {
    state = state.copyWith(
      currentTapeId: tape.id,
      status: WordAnalysisStatus.none,
      clearData: true,
      clearError: true,
      isWordMode: false,
      currentWordIndex: 0,
    );

    // 1. Try local cache first (Offline-first)
    final cached = await _service.loadCachedAnalysis(tape.id);
    if (cached != null && cached.words.isNotEmpty) {
      state = state.copyWith(
        status: WordAnalysisStatus.completed,
        data: cached,
        isWordMode: true,
      );
    }
  }

  Future<void> requestAnalysis(TapeModel tape) async {
    if (state.isAnalyzing) return;

    final backendUrl = _ref.read(settingsProvider).backendUrl;

    state = state.copyWith(
      status: WordAnalysisStatus.uploading,
      clearError: true,
    );

    try {
      // 1. Submit audio
      final jobId = await _service.submitAudioForAnalysis(backendUrl, tape);

      state = state.copyWith(status: WordAnalysisStatus.processing);

      // 2. Poll job status
      final result = await _service.pollJob(backendUrl, jobId);

      if (result != null && result.words.isNotEmpty) {
        // 3. Cache locally
        await _service.saveCachedAnalysis(tape.id, result);

        state = state.copyWith(
          status: WordAnalysisStatus.completed,
          data: result,
          isWordMode: true,
          currentWordIndex: 0,
        );
      } else {
        throw Exception('단어가 감지되지 않았습니다.');
      }
    } catch (e) {
      debugPrint('requestAnalysis error: $e');
      state = state.copyWith(
        status: WordAnalysisStatus.failed,
        errorMessage: e.toString().replaceAll('Exception:', '').trim(),
      );
    }
  }

  void toggleWordMode() {
    if (!state.isAnalyzed) return;
    state = state.copyWith(isWordMode: !state.isWordMode);
  }

  void updatePosition(Duration position) {
    if (!state.isAnalyzed) return;
    final words = state.data!.words;
    final posMs = position.inMilliseconds;

    // Find current word
    int matched = -1;
    for (int i = 0; i < words.length; i++) {
      if (posMs >= words[i].startMs && posMs <= words[i].endMs) {
        matched = i;
        break;
      } else if (words[i].startMs > posMs) {
        matched = i > 0 ? i - 1 : 0;
        break;
      }
    }

    if (matched == -1 && words.isNotEmpty) {
      matched = words.length - 1;
    }

    if (matched != state.currentWordIndex && matched >= 0) {
      state = state.copyWith(currentWordIndex: matched);
    }
  }

  Duration? getPreviousWordTarget(Duration currentPos) {
    if (!state.isAnalyzed) return null;
    final words = state.data!.words;
    final posMs = currentPos.inMilliseconds;

    // If currently after a word's start by >500ms, go to the start of current word
    // Else go to previous word
    int curIdx = state.currentWordIndex;
    if (curIdx >= 0 && curIdx < words.length) {
      final curWord = words[curIdx];
      if (posMs - curWord.startMs > 600) {
        return curWord.startDuration;
      }
    }

    final prevIdx = (curIdx - 1).clamp(0, words.length - 1);
    return words[prevIdx].startDuration;
  }

  Duration? getNextWordTarget(Duration currentPos) {
    if (!state.isAnalyzed) return null;
    final words = state.data!.words;
    int curIdx = state.currentWordIndex;
    final nextIdx = (curIdx + 1).clamp(0, words.length - 1);
    return words[nextIdx].startDuration;
  }
}

final wordAnalysisProvider = StateNotifierProvider<WordAnalysisNotifier, WordAnalysisState>((ref) {
  final service = ref.watch(wordAnalysisServiceProvider);
  return WordAnalysisNotifier(service, ref);
});
