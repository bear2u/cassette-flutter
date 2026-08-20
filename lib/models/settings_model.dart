import '../app/config.dart';

class SettingsModel {
  final int rewindStepSeconds;
  final int forwardStepSeconds;
  final bool mechanicalSound;
  final bool hapticEnabled;
  final bool rememberLastPosition;
  final String backendUrl;

  const SettingsModel({
    this.rewindStepSeconds = 3,
    this.forwardStepSeconds = 3,
    this.mechanicalSound = true,
    this.hapticEnabled = true,
    this.rememberLastPosition = true,
    this.backendUrl = AppConfig.defaultBackendUrl,
  });

  SettingsModel copyWith({
    int? rewindStepSeconds,
    int? forwardStepSeconds,
    bool? mechanicalSound,
    bool? hapticEnabled,
    bool? rememberLastPosition,
    String? backendUrl,
  }) {
    return SettingsModel(
      rewindStepSeconds: rewindStepSeconds ?? this.rewindStepSeconds,
      forwardStepSeconds: forwardStepSeconds ?? this.forwardStepSeconds,
      mechanicalSound: mechanicalSound ?? this.mechanicalSound,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      rememberLastPosition: rememberLastPosition ?? this.rememberLastPosition,
      backendUrl: backendUrl ?? this.backendUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rewindStepSeconds': rewindStepSeconds,
      'forwardStepSeconds': forwardStepSeconds,
      'mechanicalSound': mechanicalSound,
      'hapticEnabled': hapticEnabled,
      'rememberLastPosition': rememberLastPosition,
      'backendUrl': backendUrl,
    };
  }

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      rewindStepSeconds: json['rewindStepSeconds'] as int? ?? 3,
      forwardStepSeconds: json['forwardStepSeconds'] as int? ?? 3,
      mechanicalSound: json['mechanicalSound'] as bool? ?? true,
      hapticEnabled: json['hapticEnabled'] as bool? ?? true,
      rememberLastPosition: json['rememberLastPosition'] as bool? ?? true,
      backendUrl: json['backendUrl'] as String? ?? AppConfig.defaultBackendUrl,
    );
  }
}
