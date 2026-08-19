import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

class SoundEffectService {
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _tickPlayer = AudioPlayer();
  bool enabled = true;

  Future<void> init() async {
    try {
      await _sfxPlayer.setVolume(1.0);
      await _tickPlayer.setVolume(0.5);
    } catch (e) {
      debugPrint('SoundEffectService init error: $e');
    }
  }

  Future<void> playClick() async {
    if (!enabled) return;
    try {
      await _sfxPlayer.setAsset('assets/sounds/click.wav');
      await _sfxPlayer.play();
    } catch (e) {
      debugPrint('playClick error: $e');
    }
  }

  Future<void> playEject() async {
    if (!enabled) return;
    try {
      await _sfxPlayer.setAsset('assets/sounds/eject.wav');
      await _sfxPlayer.play();
    } catch (e) {
      debugPrint('playEject error: $e');
    }
  }

  Future<void> playInsert() async {
    if (!enabled) return;
    try {
      await _sfxPlayer.setAsset('assets/sounds/insert.wav');
      await _sfxPlayer.play();
    } catch (e) {
      debugPrint('playInsert error: $e');
    }
  }

  Future<void> playDoorClose() async {
    if (!enabled) return;
    try {
      await _sfxPlayer.setAsset('assets/sounds/door_close.wav');
      await _sfxPlayer.play();
    } catch (e) {
      debugPrint('playDoorClose error: $e');
    }
  }

  Future<void> playRewindTick() async {
    if (!enabled) return;
    try {
      await _tickPlayer.setAsset('assets/sounds/rewind_tick.wav');
      await _tickPlayer.play();
    } catch (e) {
      debugPrint('playRewindTick error: $e');
    }
  }

  void dispose() {
    _sfxPlayer.dispose();
    _tickPlayer.dispose();
  }
}
