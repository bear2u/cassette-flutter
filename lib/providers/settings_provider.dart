import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/settings_model.dart';
import '../services/preference_service.dart';
import 'service_providers.dart';

class SettingsNotifier extends StateNotifier<SettingsModel> {
  final PreferenceService _preferenceService;
  final Ref _ref;

  SettingsNotifier(this._preferenceService, this._ref)
      : super(_preferenceService.getSettings()) {
    _syncServices();
  }

  void _syncServices() {
    _ref.read(soundEffectServiceProvider).enabled = state.mechanicalSound;
    _ref.read(hapticServiceProvider).enabled = state.hapticEnabled;
  }

  Future<void> updateSettings(SettingsModel newSettings) async {
    state = newSettings;
    await _preferenceService.saveSettings(newSettings);
    _syncServices();
  }

  Future<void> setRewindStep(int seconds) async {
    await updateSettings(state.copyWith(rewindStepSeconds: seconds));
  }

  Future<void> setForwardStep(int seconds) async {
    await updateSettings(state.copyWith(forwardStepSeconds: seconds));
  }

  Future<void> toggleMechanicalSound(bool value) async {
    await updateSettings(state.copyWith(mechanicalSound: value));
  }

  Future<void> toggleHaptic(bool value) async {
    await updateSettings(state.copyWith(hapticEnabled: value));
  }

  Future<void> toggleRememberLastPosition(bool value) async {
    await updateSettings(state.copyWith(rememberLastPosition: value));
  }

  Future<void> setBackendUrl(String url) async {
    await updateSettings(state.copyWith(backendUrl: url.trim()));
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsModel>((ref) {
  final prefs = ref.watch(preferenceServiceProvider);
  return SettingsNotifier(prefs, ref);
});
