class TapeModel {
  final String id;
  final String title;
  final String filePath;
  final bool isAsset;
  final Duration duration;
  final Duration lastPosition;
  final DateTime lastPlayedAt;

  TapeModel({
    required this.id,
    required this.title,
    required this.filePath,
    this.isAsset = false,
    this.duration = Duration.zero,
    this.lastPosition = Duration.zero,
    DateTime? lastPlayedAt,
  }) : lastPlayedAt = lastPlayedAt ?? DateTime.now();

  TapeModel copyWith({
    String? id,
    String? title,
    String? filePath,
    bool? isAsset,
    Duration? duration,
    Duration? lastPosition,
    DateTime? lastPlayedAt,
  }) {
    return TapeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      filePath: filePath ?? this.filePath,
      isAsset: isAsset ?? this.isAsset,
      duration: duration ?? this.duration,
      lastPosition: lastPosition ?? this.lastPosition,
      lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'filePath': filePath,
      'isAsset': isAsset,
      'durationMs': duration.inMilliseconds,
      'lastPositionMs': lastPosition.inMilliseconds,
      'lastPlayedAt': lastPlayedAt.toIso8601String(),
    };
  }

  factory TapeModel.fromJson(Map<String, dynamic> json) {
    return TapeModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Tape',
      filePath: json['filePath'] as String? ?? '',
      isAsset: json['isAsset'] as bool? ?? false,
      duration: Duration(milliseconds: json['durationMs'] as int? ?? 0),
      lastPosition: Duration(milliseconds: json['lastPositionMs'] as int? ?? 0),
      lastPlayedAt: json['lastPlayedAt'] != null
          ? DateTime.tryParse(json['lastPlayedAt'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  static TapeModel demoTape() {
    return TapeModel(
      id: 'demo-sample-lesson',
      title: 'I would like to...',
      filePath: 'assets/demo/sample_lesson.mp3',
      isAsset: true,
      duration: const Duration(seconds: 63),
      lastPosition: Duration.zero,
      lastPlayedAt: DateTime.now(),
    );
  }

  static TapeModel demoTravelTape() {
    return TapeModel(
      id: 'demo-travel-english',
      title: 'Travel English Unit 2',
      filePath: 'assets/demo/travel_english.mp3',
      isAsset: true,
      duration: const Duration(seconds: 10),
      lastPosition: Duration.zero,
      lastPlayedAt: DateTime.now(),
    );
  }
}
