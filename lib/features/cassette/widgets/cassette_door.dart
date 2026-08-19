import 'dart:math';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class CassetteDoor extends StatelessWidget {
  final double openProgress; // 0.0 = closed, 1.0 = fully open (approx 60 deg)
  final VoidCallback onTap;

  const CassetteDoor({
    super.key,
    required this.openProgress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Rotation angle: 0.0 radians (closed) to ~ 1.05 radians (~60 degrees)
    final angle = openProgress * (pi * 0.33);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.translucent,
      child: Transform(
        alignment: Alignment.bottomCenter,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0022) // Realistic perspective
          ..rotateX(angle),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: RetroTheme.casingDarkBevel,
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35 * (1.0 - openProgress * 0.5)),
                blurRadius: 8,
                offset: Offset(0, 3 + 6 * openProgress),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9.5),
            child: Stack(
              children: [
                // 1. Transparent Smoked Acrylic Glass (Covers entire door window)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.05),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                        width: 1.0,
                      ),
                    ),
                    child: CustomPaint(
                      painter: _GlassReflectionPainter(),
                    ),
                  ),
                ),

                // 2. Top Header Plastic Bar of the Door: "ENGLISH STUDY CASSETTE"
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 18,
                  child: Container(
                    decoration: BoxDecoration(
                      color: RetroTheme.doorFrame,
                      border: Border(
                        bottom: BorderSide(
                          color: RetroTheme.casingDarkBevel.withValues(alpha: 0.7),
                          width: 1.0,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          offset: const Offset(0, 1),
                          blurRadius: 1,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        'ENGLISH STUDY CASSETTE',
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: RetroTheme.doorGoldText,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.8),
                              offset: const Offset(0, 0.8),
                              blurRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Left & Right Frame Borders
                Positioned(
                  top: 18,
                  bottom: 20,
                  left: 0,
                  width: 5,
                  child: Container(color: RetroTheme.doorFrame),
                ),
                Positioned(
                  top: 18,
                  bottom: 20,
                  right: 0,
                  width: 5,
                  child: Container(color: RetroTheme.doorFrame),
                ),

                // 4. Bottom Lip / Ribbed Handle
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 20,
                  child: Container(
                    decoration: BoxDecoration(
                      color: RetroTheme.doorFrame,
                      border: Border(
                        top: BorderSide(
                          color: RetroTheme.casingDarkBevel.withValues(alpha: 0.7),
                          width: 1.0,
                        ),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
                    child: Center(
                      child: Container(
                        height: 12,
                        decoration: BoxDecoration(
                          color: RetroTheme.casingDarkBevel.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(
                            color: RetroTheme.casingDeepShadow.withValues(alpha: 0.4),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(14, (index) {
                            return Container(
                              width: 1.2,
                              height: 7,
                              color: RetroTheme.casingDeepShadow.withValues(alpha: 0.4),
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassReflectionPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.15),
          Colors.white.withValues(alpha: 0.02),
          Colors.transparent,
          Colors.white.withValues(alpha: 0.06),
        ],
        stops: const [0.0, 0.35, 0.65, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
