import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';

class AutoRewindBar extends StatefulWidget {
  final VoidCallback onRewindStart;
  final VoidCallback onRewindStop;
  final bool isRewinding;

  const AutoRewindBar({
    super.key,
    required this.onRewindStart,
    required this.onRewindStop,
    this.isRewinding = false,
  });

  @override
  State<AutoRewindBar> createState() => _AutoRewindBarState();
}

class _AutoRewindBarState extends State<AutoRewindBar> {
  bool _isPressed = false;

  void _handleDown() {
    if (!_isPressed) {
      setState(() => _isPressed = true);
      widget.onRewindStart();
    }
  }

  void _handleUp() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      widget.onRewindStop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = _isPressed || widget.isRewinding;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Outer recessed bezel container
          Container(
            padding: const EdgeInsets.all(3.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: RetroTheme.casingBackground,
              border: Border.all(
                color: RetroTheme.casingDarkBevel,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: RetroTheme.casingLightBevel.withValues(alpha: 0.9),
                  offset: const Offset(0, 1),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: RetroTheme.casingDeepShadow.withValues(alpha: 0.25),
                  offset: const Offset(0, -1),
                  blurRadius: 1,
                ),
              ],
            ),
            child: Listener(
              onPointerDown: (_) => _handleDown(),
              onPointerUp: (_) => _handleUp(),
              onPointerCancel: (_) => _handleUp(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 70),
                height: 86,
                transform: Matrix4.translationValues(0, active ? 2.0 : 0, 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: active
                      ? const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF1B4240),
                            Color(0xFF23504E),
                            Color(0xFF2E6563),
                          ],
                        )
                      : RetroTheme.rewindBarGradient,
                  border: Border.all(
                    color: RetroTheme.rewindBarBorder,
                    width: 2.0,
                  ),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 3,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.45),
                            blurRadius: 5,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.15),
                            blurRadius: 0,
                            offset: const Offset(0, -1),
                          ),
                        ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      // Left Ribbed Grip & Label
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 76,
                        child: _buildLeftGrip(),
                      ),

                      // Right Ribbed Grip
                      Positioned(
                        right: 0,
                        top: 0,
                        bottom: 0,
                        width: 50,
                        child: _buildRightGrip(),
                      ),

                      // Center Main Callout & Big "되감기" Title
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Bracket Subtitle
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '[ ',
                                  style: GoogleFonts.notoSansKr(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: RetroTheme.rewindBarSubText,
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_left,
                                  color: Colors.white,
                                  size: 18,
                                ),
                                Text(
                                  ' 누르고 있기 ]',
                                  style: GoogleFonts.notoSansKr(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: RetroTheme.rewindBarText,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            // Big Bold "되감기"
                            Text(
                              '되감기',
                              style: GoogleFonts.notoSansKr(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 2.0,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.5),
                                    offset: const Offset(0, 2),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Bottom instruction caption matching screenshots:
          // ✋ 손을 떼면 바로 재생
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hand icon with rays
              Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.front_hand_outlined,
                    size: 20,
                    color: Color(0xFF4A4035),
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 3,
                      height: 3,
                      decoration: const BoxDecoration(
                        color: Color(0xFFC04028),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Text(
                '손을 떼면 바로 재생',
                style: GoogleFonts.notoSansKr(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: RetroTheme.casingGroove,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeftGrip() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: RetroTheme.rewindBarBorder.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.only(left: 8, top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AUTO\nREWIND',
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              color: RetroTheme.rewindBarSubText,
              height: 1.1,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            '◄·······',
            style: TextStyle(
              fontSize: 8,
              color: RetroTheme.rewindBarSubText,
              letterSpacing: 1.0,
            ),
          ),
          const Spacer(),
          // Horizontal subtle grip lines
          Column(
            children: List.generate(4, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 1.2),
                height: 1.2,
                width: 30,
                color: RetroTheme.rewindBarGripShadow.withValues(alpha: 0.5),
              );
            }),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildRightGrip() {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: RetroTheme.rewindBarBorder.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(14, (index) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 1.2),
              height: 1.5,
              width: 34,
              decoration: BoxDecoration(
                color: RetroTheme.rewindBarGrip,
                borderRadius: BorderRadius.circular(0.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.4),
                    offset: const Offset(0, 1),
                    blurRadius: 0,
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
