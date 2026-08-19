enum PlayerStatus {
  empty,
  loading,
  ready,
  playing,
  paused,
  rewinding,
  forwarding,
  completed,
  error,
}

class TapePlayerState {
  final PlayerStatus status;
  final Duration position;
  final Duration duration;
  final bool isHoldingRewind;
  final bool isHoldingForward;
  final String? errorMessage;

  const TapePlayerState({
    this.status = PlayerStatus.empty,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.isHoldingRewind = false,
    this.isHoldingForward = false,
    this.errorMessage,
  });

  bool get isPlaying => status == PlayerStatus.playing;
  bool get isPaused => status == PlayerStatus.paused;
  bool get isReady => status == PlayerStatus.ready;
  bool get isRewinding => status == PlayerStatus.rewinding || isHoldingRewind;
  bool get isFastForwarding => status == PlayerStatus.forwarding || isHoldingForward;
  bool get hasTape => status != PlayerStatus.empty && status != PlayerStatus.error;

  double get progress {
    if (duration.inMilliseconds <= 0) return 0.0;
    final ratio = position.inMilliseconds / duration.inMilliseconds;
    return ratio.clamp(0.0, 1.0);
  }

  TapePlayerState copyWith({
    PlayerStatus? status,
    Duration? position,
    Duration? duration,
    bool? isHoldingRewind,
    bool? isHoldingForward,
    String? errorMessage,
  }) {
    return TapePlayerState(
      status: status ?? this.status,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isHoldingRewind: isHoldingRewind ?? this.isHoldingRewind,
      isHoldingForward: isHoldingForward ?? this.isHoldingForward,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
