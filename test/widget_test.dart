import 'package:flutter_test/flutter_test.dart';
import 'package:english_caseettle/models/tape_model.dart';
import 'package:english_caseettle/models/settings_model.dart';
import 'package:english_caseettle/models/player_state.dart';
import 'package:english_caseettle/models/cassette_state.dart';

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
  });
}
