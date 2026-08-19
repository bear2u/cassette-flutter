import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:audio_session/audio_session.dart';
import '../models/tape_model.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<ProcessingState> get processingStateStream => _player.processingStateStream;

  Duration get currentPosition => _player.position;
  Duration get currentDuration => _player.duration ?? Duration.zero;
  bool get isPlaying => _player.playing;

  Future<void> init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
    } catch (e) {
      debugPrint('AudioService session configuration warning: $e');
    }
  }

  Future<Duration> loadTape(TapeModel tape) async {
    try {
      Duration? duration;
      if (tape.isAsset) {
        duration = await _player.setAsset(tape.filePath);
      } else {
        duration = await _player.setFilePath(tape.filePath);
      }
      return duration ?? Duration.zero;
    } catch (e) {
      debugPrint('AudioService loadTape error: $e');
      rethrow;
    }
  }

  Future<void> play() async {
    await _player.play();
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> stop() async {
    await _player.stop();
  }

  Future<void> seek(Duration position) async {
    final dur = currentDuration;
    Duration target = position;
    if (target < Duration.zero) {
      target = Duration.zero;
    } else if (dur > Duration.zero && target > dur) {
      target = dur;
    }
    await _player.seek(target);
  }

  Future<void> seekBy(Duration delta) async {
    final target = currentPosition + delta;
    await seek(target);
  }

  void dispose() {
    _player.dispose();
  }
}
