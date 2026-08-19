import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class IndicatorLight extends StatelessWidget {
  final String label;
  final bool isOn;
  final Color activeColor;
  final Color glowColor;
  final Color offColor;

  const IndicatorLight({
    super.key,
    required this.label,
    required this.isOn,
    required this.activeColor,
    required this.glowColor,
    required this.offColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Outer metallic / plastic bezel
        Container(
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: RetroTheme.ledRingInner,
            border: Border.all(
              color: RetroTheme.ledRingBorder,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: RetroTheme.casingLightBevel.withValues(alpha: 0.8),
                offset: const Offset(0, 1),
                blurRadius: 0.5,
              ),
              const BoxShadow(
                color: Colors.black45,
                offset: Offset(0, -0.5),
                blurRadius: 0.5,
              ),
            ],
          ),
          child: Center(
            // LED Dome
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOn ? activeColor : offColor,
                boxShadow: isOn
                    ? [
                        BoxShadow(
                          color: glowColor.withValues(alpha: 0.8),
                          blurRadius: 6,
                          spreadRadius: 2,
                        ),
                        BoxShadow(
                          color: activeColor.withValues(alpha: 0.6),
                          blurRadius: 2,
                          spreadRadius: 1,
                        ),
                      ]
                    : [
                        const BoxShadow(
                          color: Colors.black87,
                          blurRadius: 1,
                          offset: Offset(0, 1),
                        ),
                      ],
                gradient: RadialGradient(
                  center: const Alignment(-0.3, -0.4),
                  radius: 0.6,
                  colors: isOn
                      ? [
                          Colors.white.withValues(alpha: 0.9),
                          activeColor,
                          activeColor.withValues(alpha: 0.8),
                        ]
                      : [
                          offColor.withValues(alpha: 0.8),
                          offColor,
                          Colors.black.withValues(alpha: 0.9),
                        ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: RetroTheme.textMuted,
          ),
        ),
      ],
    );
  }
}
