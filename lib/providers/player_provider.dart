import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import '../models/player_state.dart';
import '../models/tape_model.dart';
import '../services/audio_service.dart';
import '../services/sound_effect_service.dart';
import '../services/haptic_service.dart';
import 'service_providers.dart';
import 'settings_provider.dart';
import 'recent_tapes_provider.dart';
import 'word_analysis_provider.dart';

class PlayerNotifier extends StateNotifier<TapePlayerState> {
  final AudioService _audioService;
  final SoundEffectService _sfxService;
  final HapticService _hapticService;
  final Ref _ref;

  StreamSubscription? _posSub;
  StreamSubscription? _stateSub;
  StreamSubscription? _procSub;
  Timer? _rewindTimer;
  int _rewindTickCounter = 0;
  TapeModel? _activeTape;

  PlayerNotifier(this._audioService, this._sfxService, this._hapticService, this._ref)
      : super(const TapePlayerState()) {
    _bindStreams();
  }

  void _bindStreams() {
    _posSub = _audioService.positionStream.listen((pos) {
      if (!state.isHoldingRewind && !state.isHoldingForward) {
        state = state.copyWith(position: pos);
        _ref.read(wordAnalysisProvider.notifier).updatePosition(pos);
        if (_activeTape != null && pos.inSeconds > 0) {
          _ref.read(recentTapesProvider.notifier).updateTapePosition(
                _activeTape!.id,
                pos,
                state.duration,
              );
        }
      }
    });

    _stateSub = _audioService.playerStateStream.listen((ps) {
      if (state.isHoldingRewind || state.isHoldingForward) return;
      if (ps.processingState == ProcessingState.completed) {
        state = state.copyWith(status: PlayerStatus.completed);
      } else if (ps.playing) {
        state = state.copyWith(status: PlayerStatus.playing);
      } else {
        if (state.status == PlayerStatus.playing) {
          state = state.copyWith(status: PlayerStatus.paused);
        }
      }
    });

    _procSub = _audioService.processingStateStream.listen((proc) {
      if (proc == ProcessingState.completed) {
        state = state.copyWith(status: PlayerStatus.completed);
      }
    });
  }

  Future<void> loadTape(TapeModel tape) async {
    _activeTape = tape;
    state = state.copyWith(
      status: PlayerStatus.loading,
      position: tape.lastPosition,
      duration: tape.duration,
      errorMessage: null,
    );

    // Automatically check cache for word analysis data
    _ref.read(wordAnalysisProvider.notifier).loadForTape(tape);

    try {
      final dur = await _audioService.loadTape(tape);
      final settings = _ref.read(settingsProvider);
      Duration startPos = Duration.zero;
      if (settings.rememberLastPosition && tape.lastPosition > Duration.zero && tape.lastPosition < dur) {
        startPos = tape.lastPosition;
        await _audioService.seek(startPos);
      }

      state = state.copyWith(
        status: PlayerStatus.ready,
        duration: dur,
        position: startPos,
      );

      _ref.read(recentTapesProvider.notifier).addTape(tape.copyWith(duration: dur));
    } catch (e) {
      debugPrint('PlayerNotifier loadTape error: $e');
      state = state.copyWith(
        status: PlayerStatus.error,
        errorMessage: 'MP3 파일을 재생할 수 없습니다.',
      );
    }
  }

  void ejectTape() {
    _audioService.stop();
    _rewindTimer?.cancel();
    _activeTape = null;
    state = const TapePlayerState(status: PlayerStatus.empty);
  }

  Future<void> togglePlayPause() async {
    if (!state.hasTape) return;
    _sfxService.playClick();
    _hapticService.mediumImpact();

    if (state.isPlaying) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> play() async {
    if (!state.hasTape) return;
    try {
      if (state.status == PlayerStatus.completed || (state.duration > Duration.zero && state.position >= state.duration)) {
        await _audioService.seek(Duration.zero);
      }
      await _audioService.play();
      state = state.copyWith(status: PlayerStatus.playing);
    } catch (e) {
      debugPrint('play error: $e');
    }
  }

  Future<void> pause() async {
    if (!state.hasTape) return;
    try {
      await _audioService.pause();
      state = state.copyWith(status: PlayerStatus.paused);
    } catch (e) {
      debugPrint('pause error: $e');
    }
  }

  // --- Step Navigation (-3s / +3s or Previous/Next Word) ---

  Future<void> stepRewind() async {
    if (!state.hasTape) return;
    final wordState = _ref.read(wordAnalysisProvider);

    if (wordState.isWordMode && wordState.isAnalyzed) {
      final target = _ref.read(wordAnalysisProvider.notifier).getPreviousWordTarget(state.position);
      if (target != null) {
        _sfxService.playRewindTick();
        _hapticService.lightImpact();
        state = state.copyWith(position: target);
        await _audioService.seek(target);
        return;
      }
    }

    _sfxService.playClick();
    _hapticService.lightImpact();

    final stepSeconds = _ref.read(settingsProvider).rewindStepSeconds;
    final target = state.position - Duration(seconds: stepSeconds);
    final clamped = target < Duration.zero ? Duration.zero : target;

    state = state.copyWith(position: clamped);
    await _audioService.seek(clamped);
  }

  Future<void> stepForward() async {
    if (!state.hasTape) return;
    final wordState = _ref.read(wordAnalysisProvider);

    if (wordState.isWordMode && wordState.isAnalyzed) {
      final target = _ref.read(wordAnalysisProvider.notifier).getNextWordTarget(state.position);
      if (target != null) {
        _sfxService.playRewindTick();
        _hapticService.lightImpact();
        state = state.copyWith(position: target);
        await _audioService.seek(target);
        return;
      }
    }

    _sfxService.playClick();
    _hapticService.lightImpact();

    final stepSeconds = _ref.read(settingsProvider).forwardStepSeconds;
    final target = state.position + Duration(seconds: stepSeconds);
    final dur = state.duration;
    final clamped = (dur > Duration.zero && target > dur) ? dur : target;

    state = state.copyWith(position: clamped);
    await _audioService.seek(clamped);
  }

  // --- 찍찍이 Auto Rewind (Touch Down / Hold / Touch Up) ---

  void startContinuousRewind() {
    if (!state.hasTape) return;
    _audioService.pause();
    _sfxService.playRewindTick();
    _hapticService.mediumImpact();

    _rewindTimer?.cancel();
    _rewindTickCounter = 0;

    state = state.copyWith(
      isHoldingRewind: true,
      isHoldingForward: false,
      status: PlayerStatus.rewinding,
    );

    // Continuous fast rewind ticks ("찍-")
    _rewindTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      final current = state.position;
      final nextMs = current.inMilliseconds - 250; // Rewind ~4x-5x speed
      final clamped = nextMs <= 0 ? Duration.zero : Duration(milliseconds: nextMs);

      state = state.copyWith(position: clamped);

      _rewindTickCounter++;
      if (_rewindTickCounter % 2 == 0) {
        _sfxService.playRewindTick();
        _hapticService.lightImpact();
      }

      if (clamped == Duration.zero) {
        timer.cancel();
      }
    });
  }

  Future<void> stopContinuousRewindAndPlay() async {
    if (!state.hasTape) return;
    _rewindTimer?.cancel();
    _rewindTimer = null;

    final targetPosition = state.position;
    state = state.copyWith(isHoldingRewind: false);

    _sfxService.playClick();
    _hapticService.heavyImpact();

    await _audioService.seek(targetPosition);
    await play();
  }

  // --- Fast Forward (Touch Down / Hold / Touch Up) ---

  void startContinuousForward() {
    if (!state.hasTape) return;
    _audioService.pause();
    _sfxService.playRewindTick();
    _hapticService.mediumImpact();

    _rewindTimer?.cancel();
    _rewindTickCounter = 0;

    state = state.copyWith(
      isHoldingForward: true,
      isHoldingRewind: false,
      status: PlayerStatus.forwarding,
    );

    // Continuous fast forward ticks
    _rewindTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      final current = state.position;
      final dur = state.duration;
      final nextMs = current.inMilliseconds + 250; // Forward ~4x-5x speed
      final clamped = (dur > Duration.zero && Duration(milliseconds: nextMs) > dur)
          ? dur
          : Duration(milliseconds: nextMs);

      state = state.copyWith(position: clamped);

      _rewindTickCounter++;
      if (_rewindTickCounter % 2 == 0) {
        _sfxService.playRewindTick();
        _hapticService.lightImpact();
      }

      if (dur > Duration.zero && clamped >= dur) {
        timer.cancel();
      }
    });
  }

  Future<void> stopContinuousForwardAndPlay() async {
    if (!state.hasTape) return;
    _rewindTimer?.cancel();
    _rewindTimer = null;

    final targetPosition = state.position;
    state = state.copyWith(isHoldingForward: false);

    _sfxService.playClick();
    _hapticService.heavyImpact();

    await _audioService.seek(targetPosition);
    await play();
  }

  Future<void> seekToProgress(double progressRatio) async {
    if (!state.hasTape || state.duration == Duration.zero) return;
    final targetMs = (state.duration.inMilliseconds * progressRatio.clamp(0.0, 1.0)).toInt();
    final target = Duration(milliseconds: targetMs);
    state = state.copyWith(position: target);
    await _audioService.seek(target);
  }

  @override
  void dispose() {
    _posSub?.cancel();
    _stateSub?.cancel();
    _procSub?.cancel();
    _rewindTimer?.cancel();
    super.dispose();
  }
}

final playerProvider = StateNotifierProvider<PlayerNotifier, TapePlayerState>((ref) {
  final audio = ref.watch(audioServiceProvider);
  final sfx = ref.watch(soundEffectServiceProvider);
  final haptic = ref.watch(hapticServiceProvider);
  return PlayerNotifier(audio, sfx, haptic, ref);
});
