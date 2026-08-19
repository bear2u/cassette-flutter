import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/tape_model.dart';
import '../models/settings_model.dart';

class PreferenceService {
  static const String _keyRecentTapes = 'recent_tapes_v1';
  static const String _keyLastTapeId = 'last_tape_id_v1';
  static const String _keySettings = 'app_settings_v1';

  final SharedPreferences _prefs;

  PreferenceService(this._prefs);

  static Future<PreferenceService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferenceService(prefs);
  }

  // Settings
  SettingsModel getSettings() {
    final raw = _prefs.getString(_keySettings);
    if (raw == null) return const SettingsModel();
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return SettingsModel.fromJson(map);
    } catch (_) {
      return const SettingsModel();
    }
  }

  Future<void> saveSettings(SettingsModel settings) async {
    await _prefs.setString(_keySettings, jsonEncode(settings.toJson()));
  }

  // Recent Tapes (Max 10)
  List<TapeModel> getRecentTapes() {
    final raw = _prefs.getString(_keyRecentTapes);
    if (raw == null) {
      // Default initial recent tape is the demo tape
      return [TapeModel.demoTape(), TapeModel.demoTravelTape()];
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final tapes = list
          .map((item) => TapeModel.fromJson(item as Map<String, dynamic>))
          .toList();
      if (tapes.isEmpty) {
        return [TapeModel.demoTape(), TapeModel.demoTravelTape()];
      }
      return tapes;
    } catch (_) {
      return [TapeModel.demoTape(), TapeModel.demoTravelTape()];
    }
  }

  Future<void> saveRecentTapes(List<TapeModel> tapes) async {
    // Keep maximum 10 tapes
    final trimmed = tapes.take(10).toList();
    final jsonList = trimmed.map((t) => t.toJson()).toList();
    await _prefs.setString(_keyRecentTapes, jsonEncode(jsonList));
  }

  Future<void> addOrUpdateRecentTape(TapeModel tape) async {
    final list = getRecentTapes();
    final existingIndex = list.indexWhere((t) => t.id == tape.id || (t.filePath.isNotEmpty && t.filePath == tape.filePath));
    if (existingIndex >= 0) {
      list.removeAt(existingIndex);
    }
    list.insert(0, tape);
    await saveRecentTapes(list);
  }

  // Last Tape ID
  String? getLastTapeId() {
    return _prefs.getString(_keyLastTapeId);
  }

  Future<void> saveLastTapeId(String? id) async {
    if (id == null) {
      await _prefs.remove(_keyLastTapeId);
    } else {
      await _prefs.setString(_keyLastTapeId, id);
    }
  }
}
