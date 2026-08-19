import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../models/cassette_state.dart';
import '../models/tape_model.dart';
import '../services/sound_effect_service.dart';
import '../services/haptic_service.dart';
import 'service_providers.dart';
import 'player_provider.dart';

class CassetteNotifier extends StateNotifier<CassetteDeckState> {
  final SoundEffectService _sfx;
  final HapticService _haptic;
  final Ref _ref;

  CassetteNotifier(this._sfx, this._haptic, this._ref)
      : super(const CassetteDeckState()) {
    // Initial tape load from demo if first time or default
    _initDefaultTape();
  }

  void _initDefaultTape() {
    final defaultTape = TapeModel.demoTape();
    state = state.copyWith(
      doorStatus: CassetteDoorStatus.closed,
      doorAngle: 0.0,
      currentTape: defaultTape,
    );
    Future.microtask(() {
      _ref.read(playerProvider.notifier).loadTape(defaultTape);
    });
  }

  // EJECT / Open Door
  Future<void> ejectOrOpenDoor() async {
    if (state.isOpen) {
      // If already open, close it
      await closeDoor();
      return;
    }

    _ref.read(playerProvider.notifier).pause();
    _sfx.playEject();
    _haptic.heavyImpact();

    state = state.copyWith(
      doorStatus: CassetteDoorStatus.opening,
      isEjecting: true,
    );

    // Simulate door opening animation transition
    await Future.delayed(const Duration(milliseconds: 350));
    state = state.copyWith(
      doorStatus: CassetteDoorStatus.open,
      doorAngle: 1.0,
      isEjecting: false,
    );

    // Automatically invoke File Picker after door opens
    await pickAndInsertTape();
  }

  // Open Door without automatically picking file
  Future<void> openDoorOnly() async {
    if (state.isOpen) return;
    _ref.read(playerProvider.notifier).pause();
    _sfx.playEject();
    _haptic.mediumImpact();

    state = state.copyWith(doorStatus: CassetteDoorStatus.opening);
    await Future.delayed(const Duration(milliseconds: 350));
    state = state.copyWith(
      doorStatus: CassetteDoorStatus.open,
      doorAngle: 1.0,
    );
  }

  // Close Door
  Future<void> closeDoor() async {
    if (state.isClosed) return;
    _sfx.playDoorClose();
    _haptic.mediumImpact();

    state = state.copyWith(doorStatus: CassetteDoorStatus.closing);
    await Future.delayed(const Duration(milliseconds: 300));
    state = state.copyWith(
      doorStatus: CassetteDoorStatus.closed,
      doorAngle: 0.0,
    );
  }

  // File Picker & Tape Insertion
  Future<void> pickAndInsertTape() async {
    if (!state.isOpen) {
      await openDoorOnly();
    }

    state = state.copyWith(isSelectingFile: true);

    try {
      final result = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3'],
      );

      state = state.copyWith(isSelectingFile: false);

      if (result.isNotEmpty && result.first.path != null) {
        final file = result.first;
        final rawName = file.name;
        // Clean title (remove extension)
        final cleanTitle = rawName.replaceAll(RegExp(r'\.mp3$', caseSensitive: false), '');

        final newTape = TapeModel(
          id: 'tape-${DateTime.now().millisecondsSinceEpoch}',
          title: cleanTitle.isEmpty ? 'Untitled Track' : cleanTitle,
          filePath: file.path!,
          isAsset: false,
        );

        await insertTapeAnimationAndLoad(newTape);
      }
      // If cancelled: door stays OPEN as specified in Section 8 of plan.md
    } catch (e) {
      debugPrint('pickAndInsertTape error: $e');
      state = state.copyWith(isSelectingFile: false);
    }
  }

  // Insert tape (from recent list or picker) with realistic sequence
  Future<void> insertTapeAnimationAndLoad(TapeModel tape) async {
    if (!state.isOpen) {
      await openDoorOnly();
    }

    // Step 1: Eject old tape from player
    _ref.read(playerProvider.notifier).ejectTape();

    // Step 2: Slide animation
    state = state.copyWith(
      isInserting: true,
      currentTape: tape,
    );
    _sfx.playInsert();
    _haptic.mediumImpact();

    await Future.delayed(const Duration(milliseconds: 350));
    state = state.copyWith(isInserting: false);

    // Step 3: Close door
    await closeDoor();

    // Step 4: Load audio into player
    await _ref.read(playerProvider.notifier).loadTape(tape);
  }
}

final cassetteProvider = StateNotifierProvider<CassetteNotifier, CassetteDeckState>((ref) {
  final sfx = ref.watch(soundEffectServiceProvider);
  final haptic = ref.watch(hapticServiceProvider);
  return CassetteNotifier(sfx, haptic, ref);
});
