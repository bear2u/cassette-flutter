import 'dart:math';
import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class CassetteReel extends StatelessWidget {
  final double angle;
  final double size;

  const CassetteReel({
    super.key,
    required this.angle,
    this.size = 52.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Transform.rotate(
        angle: angle,
        child: CustomPaint(
          size: Size(size, size),
          painter: _CassetteReelPainter(),
        ),
      ),
    );
  }
}

class _CassetteReelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;

    // 1. Outer rim of the white spool hub
    final outerRimPaint = Paint()
      ..color = RetroTheme.tapeReelWhite
      ..style = PaintingStyle.fill;

    final outerRimShadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawCircle(center, outerRadius, outerRimPaint);
    canvas.drawCircle(center, outerRadius, outerRimShadow);

    // 2. Beveled groove on the spool
    final groovePaint = Paint()
      ..color = RetroTheme.tapeReelSpoke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, outerRadius * 0.78, groovePaint);

    // 3. Inner recessed dark area
    final innerDarkPaint = Paint()
      ..color = const Color(0xFF141517)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius * 0.58, innerDarkPaint);

    // 4. Draw 6 teeth (cogs) around the center spindle hole
    final toothPaint = Paint()
      ..color = RetroTheme.tapeReelWhite
      ..style = PaintingStyle.fill;

    const numTeeth = 6;
    final toothRadius = outerRadius * 0.54;
    final toothInnerRadius = outerRadius * 0.35;

    for (int i = 0; i < numTeeth; i++) {
      final a = (i * 2 * pi) / numTeeth;
      final sweepAngle = pi / 9; // Tooth angular width

      final path = Path();
      path.arcTo(
        Rect.fromCircle(center: center, radius: toothRadius),
        a - sweepAngle / 2,
        sweepAngle,
        false,
      );
      path.lineTo(
        center.dx + toothInnerRadius * cos(a + sweepAngle / 3),
        center.dy + toothInnerRadius * sin(a + sweepAngle / 3),
      );
      path.lineTo(
        center.dx + toothInnerRadius * cos(a - sweepAngle / 3),
        center.dy + toothInnerRadius * sin(a - sweepAngle / 3),
      );
      path.close();

      canvas.drawPath(path, toothPaint);
    }

    // 5. Spindle axle hole in center
    final centerAxlePaint = Paint()
      ..color = const Color(0xFF2A2C30)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius * 0.26, centerAxlePaint);

    // 6. Center metallic dot
    final centerPinPaint = Paint()
      ..color = const Color(0xFF8E959E)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius * 0.12, centerPinPaint);
  }

  @override
  bool shouldRepaint(covariant _CassetteReelPainter oldDelegate) => false;
}
