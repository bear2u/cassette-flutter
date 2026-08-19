import 'package:flutter/material.dart';
import '../../../app/theme.dart';

class SpeakerGrill extends StatelessWidget {
  final int rows;
  final int cols;

  const SpeakerGrill({
    super.key,
    this.rows = 7,
    this.cols = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: RetroTheme.speakerGrillBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: RetroTheme.casingDarkBevel.withValues(alpha: 0.6),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: RetroTheme.casingLightBevel.withValues(alpha: 0.8),
            offset: const Offset(0, 1),
            blurRadius: 0,
          ),
          BoxShadow(
            color: RetroTheme.casingDeepShadow.withValues(alpha: 0.15),
            offset: const Offset(0, -1),
            blurRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(rows, (r) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 2.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(cols, (c) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2.0),
                  width: 3.5,
                  height: 3.5,
                  decoration: BoxDecoration(
                    color: RetroTheme.speakerHole,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: RetroTheme.casingLightBevel.withValues(alpha: 0.7),
                        offset: const Offset(0, 0.6),
                        blurRadius: 0,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        offset: const Offset(0, -0.6),
                        blurRadius: 0.3,
                      ),
                    ],
                  ),
                );
              }),
            ),
          );
        }),
      ),
    );
  }
}
