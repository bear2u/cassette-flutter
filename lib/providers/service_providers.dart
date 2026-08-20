import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/audio_service.dart';
import '../services/sound_effect_service.dart';
import '../services/haptic_service.dart';
import '../services/preference_service.dart';
import '../services/word_analysis_service.dart';

final audioServiceProvider = Provider<AudioService>((ref) {
  final service = AudioService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final soundEffectServiceProvider = Provider<SoundEffectService>((ref) {
  final service = SoundEffectService();
  service.init();
  ref.onDispose(() => service.dispose());
  return service;
});

final hapticServiceProvider = Provider<HapticService>((ref) {
  return HapticService();
});

final preferenceServiceProvider = Provider<PreferenceService>((ref) {
  throw UnimplementedError('Initialize preferenceServiceProvider in main.dart');
});

final wordAnalysisServiceProvider = Provider<WordAnalysisService>((ref) {
  return WordAnalysisService();
});
