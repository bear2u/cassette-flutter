class WordTiming {
  final int index;
  final String text;
  final int startMs;
  final int endMs;

  const WordTiming({
    required this.index,
    required this.text,
    required this.startMs,
    required this.endMs,
  });

  Duration get startDuration => Duration(milliseconds: startMs);
  Duration get endDuration => Duration(milliseconds: endMs);

  Map<String, dynamic> toJson() => {
        'index': index,
        'text': text,
        'startMs': startMs,
        'endMs': endMs,
      };

  factory WordTiming.fromJson(Map<String, dynamic> json) => WordTiming(
        index: json['index'] as int? ?? 0,
        text: json['text'] as String? ?? '',
        startMs: json['startMs'] as int? ?? 0,
        endMs: json['endMs'] as int? ?? 0,
      );
}

class WordAnalysisData {
  final String jobId;
  final int durationMs;
  final String transcript;
  final List<WordTiming> words;

  const WordAnalysisData({
    required this.jobId,
    required this.durationMs,
    required this.transcript,
    required this.words,
  });

  Map<String, dynamic> toJson() => {
        'jobId': jobId,
        'durationMs': durationMs,
        'transcript': transcript,
        'words': words.map((w) => w.toJson()).toList(),
      };

  factory WordAnalysisData.fromJson(Map<String, dynamic> json) => WordAnalysisData(
        jobId: json['jobId'] as String? ?? '',
        durationMs: json['durationMs'] as int? ?? 0,
        transcript: json['transcript'] as String? ?? '',
        words: (json['words'] as List<dynamic>?)
                ?.map((w) => WordTiming.fromJson(w as Map<String, dynamic>))
                .toList() ??
            [],
      );
}

enum WordAnalysisStatus {
  none,
  uploading,
  processing,
  completed,
  failed,
}
