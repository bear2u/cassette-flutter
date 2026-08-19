import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../models/tape_model.dart';
import 'cassette_reel.dart';

class CassetteTape extends StatelessWidget {
  final TapeModel? tape;
  final double reelAngle;
  final Duration position;
  final Duration duration;
  final double progress;
  final ValueChanged<double>? onSeekProgress;

  const CassetteTape({
    super.key,
    required this.tape,
    required this.reelAngle,
    required this.position,
    required this.duration,
    required this.progress,
    this.onSeekProgress,
  });

  String _formatTime(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final title = tape?.title ?? 'NO TAPE';
    final hasTape = tape != null;

    return AspectRatio(
      aspectRatio: 1.58, // Standard cassette aspect ratio
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: RetroTheme.tapeCartridgeGradient,
          border: Border.all(
            color: const Color(0xFF101112),
            width: 2.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // 1. Screws at the four corners
            _buildScrew(top: 6, left: 6),
            _buildScrew(top: 6, right: 6),
            _buildScrew(bottom: 6, left: 6),
            _buildScrew(bottom: 6, right: 6),

            // 2. Main Cassette Body Layout
            Column(
              children: [
                const SizedBox(height: 10),
                // --- Top Label Area ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F2E4), // Crisp retro paper ivory
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: const Color(0xFFDDD2BC),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        // Red accent stripe matching front.png
                        Positioned(
                          top: 6,
                          left: 10,
                          right: 10,
                          child: Container(
                            height: 1.5,
                            color: const Color(0xFFB53D31).withValues(alpha: 0.8),
                          ),
                        ),
                        // Tape title text (Deep dark navy, bold serif matching front.png)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.sourceSerif4(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: hasTape ? const Color(0xFF152A3C) : const Color(0xFF8A7E6B),
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // --- Center Window Area (Reels & Tape Spools) ---
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF0F1012),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: const Color(0xFF2C2E33),
                          width: 1.5,
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Tape spools & Reels
                          Positioned.fill(
                            child: Row(
                              children: [
                                // Left Spool & Reel (Shrinks with progress)
                                Expanded(
                                  child: Center(
                                    child: _buildSpoolWithTape(
                                      isLeft: true,
                                      progress: progress,
                                      angle: reelAngle,
                                    ),
                                  ),
                                ),
                                // Center window scale gauge marks (100  50  0)
                                _buildCenterGauge(),
                                // Right Spool & Reel (Grows with progress)
                                Expanded(
                                  child: Center(
                                    child: _buildSpoolWithTape(
                                      isLeft: false,
                                      progress: progress,
                                      angle: reelAngle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Interactive Seek Area overlay
                          if (hasTape && onSeekProgress != null)
                            Positioned.fill(
                              child: GestureDetector(
                                behavior: HitTestBehavior.translucent,
                                onHorizontalDragUpdate: (details) {
                                  final box = context.findRenderObject() as RenderBox?;
                                  if (box != null) {
                                    final localX = details.localPosition.dx;
                                    final ratio = (localX / box.size.width).clamp(0.0, 1.0);
                                    onSeekProgress!(ratio);
                                  }
                                },
                                onTapDown: (details) {
                                  final box = context.findRenderObject() as RenderBox?;
                                  if (box != null) {
                                    final localX = details.localPosition.dx;
                                    final ratio = (localX / box.size.width).clamp(0.0, 1.0);
                                    onSeekProgress!(ratio);
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // --- Bottom Bar: Time Counter ---
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF090E14),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: const Color(0xFF1E2833),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Left empty space for balance
                        const SizedBox(width: 40),
                        // Digital LCD Counter
                        Text(
                          hasTape ? _formatTime(position) : '--:--',
                          style: GoogleFonts.spaceMono(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: hasTape ? RetroTheme.counterText : RetroTheme.counterTextDim,
                            letterSpacing: 2.0,
                          ),
                        ),
                        // Right Label: TIME COUNTER [icon]
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'TIME COUNTER',
                              style: TextStyle(
                                fontSize: 7.5,
                                fontWeight: FontWeight.w800,
                                color: RetroTheme.counterLabel,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Container(
                              width: 12,
                              height: 7,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(1.5),
                                border: Border.all(
                                  color: RetroTheme.counterLabel,
                                  width: 0.8,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 5,
                                  height: 3,
                                  color: RetroTheme.counterLabel,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpoolWithTape({
    required bool isLeft,
    required double progress,
    required double angle,
  }) {
    // Left spool starts with full tape (radius ~36) and shrinks to min (~26)
    // Right spool starts with min tape (~26) and grows to full (~36)
    final tapeRadius = isLeft
        ? 26.0 + (1.0 - progress) * 12.0
        : 26.0 + progress * 12.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Brown Magnetic Tape bulk wound around the hub
        Container(
          width: tapeRadius * 2,
          height: tapeRadius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: RetroTheme.tapeMagneticRibbon,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 3,
              ),
            ],
            gradient: RadialGradient(
              colors: [
                const Color(0xFF5B3D28),
                RetroTheme.tapeMagneticRibbon,
                const Color(0xFF2E1E14),
              ],
            ),
          ),
        ),
        // The rotating white reel
        CassetteReel(angle: angle, size: 48),
      ],
    );
  }

  Widget _buildCenterGauge() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Ticks & ruler
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTick('100'),
            const SizedBox(width: 12),
            _buildTick('50'),
            const SizedBox(width: 12),
            _buildTick('0'),
          ],
        ),
      ],
    );
  }

  Widget _buildTick(String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 1,
          height: 10,
          color: const Color(0xFF8C95A0),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 7.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF8C95A0),
          ),
        ),
      ],
    );
  }

  Widget _buildScrew({double? top, double? bottom, double? left, double? right}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 6.5,
        height: 6.5,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF4A4E54),
          border: Border.all(color: const Color(0xFF1F2124), width: 0.8),
        ),
        child: Center(
          child: Container(
            width: 3.5,
            height: 0.8,
            color: const Color(0xFF8C939E),
          ),
        ),
      ),
    );
  }
}
