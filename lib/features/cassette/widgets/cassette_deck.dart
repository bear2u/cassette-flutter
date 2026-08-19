import 'package:flutter/material.dart';
import '../../../app/theme.dart';
import '../../../models/cassette_state.dart';
import 'cassette_tape.dart';
import 'cassette_door.dart';

class CassetteDeck extends StatefulWidget {
  final CassetteDeckState deckState;
  final double reelAngle;
  final Duration position;
  final Duration duration;
  final double progress;
  final VoidCallback onDoorTap;
  final VoidCallback? onLongPress;
  final ValueChanged<double>? onSeekProgress;
  final VoidCallback? onPickTape;

  const CassetteDeck({
    super.key,
    required this.deckState,
    required this.reelAngle,
    required this.position,
    required this.duration,
    required this.progress,
    required this.onDoorTap,
    this.onLongPress,
    this.onSeekProgress,
    this.onPickTape,
  });

  @override
  State<CassetteDeck> createState() => _CassetteDeckState();
}

class _CassetteDeckState extends State<CassetteDeck> with SingleTickerProviderStateMixin {
  late AnimationController _doorAnimCtrl;
  late Animation<double> _doorAnimation;

  @override
  void initState() {
    super.initState();
    _doorAnimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _doorAnimation = CurvedAnimation(
      parent: _doorAnimCtrl,
      curve: Curves.easeInOutCubic,
    );

    if (widget.deckState.isOpen) {
      _doorAnimCtrl.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant CassetteDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.deckState.doorStatus == CassetteDoorStatus.opening || widget.deckState.doorStatus == CassetteDoorStatus.open) {
      _doorAnimCtrl.forward();
    } else if (widget.deckState.doorStatus == CassetteDoorStatus.closing || widget.deckState.doorStatus == CassetteDoorStatus.closed) {
      _doorAnimCtrl.reverse();
    }
  }

  @override
  void dispose() {
    _doorAnimCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasTape = widget.deckState.hasTape;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: GestureDetector(
        onLongPress: widget.onLongPress,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: RetroTheme.casingBackground,
            border: Border.all(
              color: RetroTheme.casingBorder,
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: RetroTheme.casingLightBevel.withValues(alpha: 0.9),
                offset: const Offset(-1, -1),
                blurRadius: 1,
              ),
              BoxShadow(
                color: RetroTheme.casingDeepShadow.withValues(alpha: 0.4),
                offset: const Offset(2, 3),
                blurRadius: 4,
              ),
            ],
          ),
          padding: const EdgeInsets.all(8.0),
          child: AspectRatio(
            aspectRatio: 1.55,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Recessed dark cassette well (Chamber)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: RetroTheme.wellDarkBackground,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFF282420),
                        width: 2.0,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black87,
                          blurRadius: 8,
                          offset: Offset(0, 4),
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Internal Mechanical components (Tape head & guide pins)
                        _buildInternalMechanisms(),

                        // If empty, show prompt
                        if (!hasTape)
                          Center(
                            child: GestureDetector(
                              onTap: widget.onPickTape,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.file_upload_outlined,
                                    size: 32,
                                    color: RetroTheme.casingDarkBevel,
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    '테이프 없음',
                                    style: TextStyle(
                                      color: RetroTheme.casingLightBevel,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '터치하여 MP3를 선택하세요',
                                    style: TextStyle(
                                      color: RetroTheme.casingDarkBevel.withValues(alpha: 0.8),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // 2. The Cassette Tape inside
                if (hasTape)
                  Positioned.fill(
                    child: AnimatedSlide(
                      offset: widget.deckState.isInserting ? const Offset(0, -0.3) : Offset.zero,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: CassetteTape(
                        tape: widget.deckState.currentTape,
                        reelAngle: widget.reelAngle,
                        position: widget.position,
                        duration: widget.duration,
                        progress: widget.progress,
                        onSeekProgress: widget.onSeekProgress,
                      ),
                    ),
                  ),

                // 3. The 3D Hinged Door on top
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _doorAnimation,
                    builder: (context, child) {
                      return CassetteDoor(
                        openProgress: _doorAnimation.value,
                        onTap: widget.onDoorTap,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInternalMechanisms() {
    return Stack(
      children: [
        // Left Spindle Pin
        Positioned(
          left: 60,
          top: 0,
          bottom: 0,
          child: Center(
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: RetroTheme.wellMetallicPin,
              ),
            ),
          ),
        ),
        // Right Spindle Pin
        Positioned(
          right: 60,
          top: 0,
          bottom: 0,
          child: Center(
            child: Container(
              width: 14,
              height: 14,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: RetroTheme.wellMetallicPin,
              ),
            ),
          ),
        ),
        // Bottom Magnetic Playback Head
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 24,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF68737E),
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: const Color(0xFF404850), width: 1),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
