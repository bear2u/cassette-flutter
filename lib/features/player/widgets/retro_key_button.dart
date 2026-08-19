import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';

class RetroKeyButton extends StatefulWidget {
  final Widget iconWidget;
  final String label;
  final VoidCallback? onPressed;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;
  final bool isDepressed;
  final double size;

  const RetroKeyButton({
    super.key,
    required this.iconWidget,
    required this.label,
    this.onPressed,
    this.onHoldStart,
    this.onHoldEnd,
    this.isDepressed = false,
    this.size = 78.0,
  });

  @override
  State<RetroKeyButton> createState() => _RetroKeyButtonState();
}

class _RetroKeyButtonState extends State<RetroKeyButton> {
  bool _isTappedDown = false;

  void _handleDown() {
    setState(() {
      _isTappedDown = true;
    });
    if (widget.onHoldStart != null) {
      widget.onHoldStart!();
    }
  }

  void _handleUp() {
    setState(() {
      _isTappedDown = false;
    });

    if (widget.onHoldEnd != null) {
      widget.onHoldEnd!();
    } else if (widget.onPressed != null) {
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDown = _isTappedDown || widget.isDepressed;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Listener(
          onPointerDown: (_) => _handleDown(),
          onPointerUp: (_) => _handleUp(),
          onPointerCancel: (_) => _handleUp(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            width: widget.size,
            height: widget.size * 0.95,
            transform: Matrix4.translationValues(0, isDown ? 2.5 : 0, 0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: isDown
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFE2D7C0),
                        Color(0xFFEDE3CE),
                        Color(0xFFF2EAD8),
                      ],
                    )
                  : RetroTheme.buttonGradient,
              border: Border.all(
                color: isDown ? RetroTheme.buttonKeyShadow : RetroTheme.buttonKeyBevel,
                width: 1.5,
              ),
              boxShadow: isDown
                  ? [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        offset: const Offset(0, 1.5),
                        blurRadius: 2,
                      ),
                      BoxShadow(
                        color: RetroTheme.casingLightBevel.withValues(alpha: 0.8),
                        offset: const Offset(0, -1),
                        blurRadius: 0,
                      ),
                    ]
                  : [
                      BoxShadow(
                        color: RetroTheme.buttonKeyShadow.withValues(alpha: 0.6),
                        offset: const Offset(0, 4),
                        blurRadius: 3,
                      ),
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        offset: const Offset(0, 5),
                        blurRadius: 4,
                      ),
                      BoxShadow(
                        color: RetroTheme.casingLightBevel.withValues(alpha: 0.9),
                        offset: const Offset(0, -1),
                        blurRadius: 0,
                      ),
                    ],
            ),
            child: Stack(
              children: [
                // Top inner highlight line
                Positioned(
                  top: 2,
                  left: 4,
                  right: 4,
                  child: Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),

                // Center Icon
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: widget.iconWidget,
                  ),
                ),

                // Bottom Tactile Ridges (Ribbed grip)
                Positioned(
                  bottom: 5,
                  left: 8,
                  right: 8,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(3, (index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 0.8),
                        height: 1.8,
                        decoration: BoxDecoration(
                          color: RetroTheme.buttonKeyBevel.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.6),
                              offset: const Offset(0, 0.8),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Korean Label below button
        Text(
          widget.label,
          style: GoogleFonts.notoSansKr(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: RetroTheme.buttonLabel,
          ),
        ),
      ],
    );
  }
}
