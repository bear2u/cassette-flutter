import 'package:flutter_test/flutter_test.dart';
import 'package:english_caseettle/models/tape_model.dart';
import 'package:english_caseettle/models/settings_model.dart';
import 'package:english_caseettle/models/player_state.dart';
import 'package:english_caseettle/models/cassette_state.dart';
import 'package:english_caseettle/models/word_timing.dart';
import 'package:english_caseettle/providers/word_analysis_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('English Cassette Models & States', () {
    test('TapeModel serialization and properties', () {
      final tape = TapeModel.demoTape();
      expect(tape.title, equals('I would like to...'));
      expect(tape.isAsset, isTrue);

      final json = tape.toJson();
      final restored = TapeModel.fromJson(json);
      expect(restored.title, equals(tape.title));
      expect(restored.filePath, equals(tape.filePath));
    });

    test('SettingsModel defaults and copyWith', () {
      const settings = SettingsModel();
      expect(settings.rewindStepSeconds, equals(3));
      expect(settings.forwardStepSeconds, equals(3));
      expect(settings.mechanicalSound, isTrue);
      expect(settings.hapticEnabled, isTrue);
      expect(settings.backendUrl, equals('http://127.0.0.1:8000'));

      final updated = settings.copyWith(rewindStepSeconds: 5, mechanicalSound: false);
      expect(updated.rewindStepSeconds, equals(5));
      expect(updated.mechanicalSound, isFalse);
    });

    test('TapePlayerState progress and status', () {
      const state = TapePlayerState(
        status: PlayerStatus.playing,
        position: Duration(seconds: 30),
        duration: Duration(seconds: 60),
      );
      expect(state.isPlaying, isTrue);
      expect(state.progress, closeTo(0.5, 0.001));
    });

    test('CassetteDeckState door and tape mechanics', () {
      const deck = CassetteDeckState(
        doorStatus: CassetteDoorStatus.closed,
      );
      expect(deck.isClosed, isTrue);
      expect(deck.isOpen, isFalse);

      final openDeck = deck.copyWith(
        doorStatus: CassetteDoorStatus.open,
        doorAngle: 1.0,
      );
      expect(openDeck.isOpen, isTrue);
      expect(openDeck.doorAngle, equals(1.0));
    });

    test('WordTiming & WordAnalysisData serialization', () {
      const data = WordAnalysisData(
        jobId: 'job-123',
        durationMs: 5000,
        transcript: 'I would like coffee',
        words: [
          WordTiming(index: 0, text: 'I', startMs: 100, endMs: 300),
          WordTiming(index: 1, text: 'would', startMs: 350, endMs: 600),
          WordTiming(index: 2, text: 'like', startMs: 650, endMs: 900),
          WordTiming(index: 3, text: 'coffee', startMs: 950, endMs: 1300),
        ],
      );

      final json = data.toJson();
      final restored = WordAnalysisData.fromJson(json);

      expect(restored.jobId, equals('job-123'));
      expect(restored.words.length, equals(4));
      expect(restored.words[1].text, equals('would'));
      expect(restored.words[1].startMs, equals(350));
    });

    test('WordAnalysisState word navigation and boundaries', () {
      const data = WordAnalysisData(
        jobId: 'job-123',
        durationMs: 5000,
        transcript: 'I would like',
        words: [
          WordTiming(index: 0, text: 'I', startMs: 100, endMs: 300),
          WordTiming(index: 1, text: 'would', startMs: 500, endMs: 900),
          WordTiming(index: 2, text: 'like', startMs: 1000, endMs: 1400),
        ],
      );

      final state = const WordAnalysisState().copyWith(
        status: WordAnalysisStatus.completed,
        data: data,
        isWordMode: true,
        currentWordIndex: 1,
      );

      expect(state.isAnalyzed, isTrue);
      expect(state.currentWord?.text, equals('would'));
      expect(state.totalWords, equals(3));
    });
  });
}
