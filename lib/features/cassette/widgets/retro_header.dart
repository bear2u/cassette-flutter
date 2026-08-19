import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import 'speaker_grill.dart';
import 'indicator_light.dart';

class RetroHeader extends StatelessWidget {
  final bool powerOn;
  final bool tapeOn;
  final VoidCallback? onSettingsTap;

  const RetroHeader({
    super.key,
    required this.powerOn,
    required this.tapeOn,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Speaker Grill
          const SpeakerGrill(rows: 7, cols: 4),

          // Center Title + Star
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Star with decorative lines
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(left: 16, right: 6),
                        height: 1.2,
                        color: RetroTheme.casingDarkBevel.withValues(alpha: 0.7),
                      ),
                    ),
                    const Icon(
                      Icons.star,
                      size: 14,
                      color: Color(0xFFC85A32),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.only(left: 6, right: 16),
                        height: 1.2,
                        color: RetroTheme.casingDarkBevel.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                // Title Text
                Text(
                  '영어 찍찍이',
                  style: GoogleFonts.blackHanSans(
                    fontSize: 26,
                    color: RetroTheme.textTitle,
                    letterSpacing: 1.2,
                    shadows: [
                      Shadow(
                        color: RetroTheme.casingLightBevel.withValues(alpha: 0.9),
                        offset: const Offset(0, 1),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Right Indicator Lights (POWER & TAPE) + Settings button
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IndicatorLight(
                label: 'POWER',
                isOn: powerOn,
                activeColor: RetroTheme.ledPowerOn,
                glowColor: RetroTheme.ledPowerGlow,
                offColor: RetroTheme.ledPowerOff,
              ),
              const SizedBox(width: 8),
              IndicatorLight(
                label: 'TAPE',
                isOn: tapeOn,
                activeColor: RetroTheme.ledTapeOn,
                glowColor: RetroTheme.ledTapeGlow,
                offColor: RetroTheme.ledTapeOff,
              ),
              if (onSettingsTap != null) ...[
                const SizedBox(width: 6),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                  icon: const Icon(
                    Icons.settings_outlined,
                    size: 16,
                    color: RetroTheme.textMuted,
                  ),
                  onPressed: onSettingsTap,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
