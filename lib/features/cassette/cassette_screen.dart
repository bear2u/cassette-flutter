import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/theme.dart';
import '../../app/responsive.dart';
import '../../models/player_state.dart';
import '../../models/tape_model.dart';
import '../../providers/player_provider.dart';
import '../../providers/cassette_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/recent_tapes_provider.dart';
import 'widgets/retro_header.dart';
import 'widgets/cassette_deck.dart';
import '../player/widgets/retro_key_button.dart';
import '../player/widgets/auto_rewind_bar.dart';
import '../library/widgets/recent_tapes_sheet.dart';
import '../settings/widgets/settings_sheet.dart';

class CassetteScreen extends ConsumerStatefulWidget {
  const CassetteScreen({super.key});

  @override
  ConsumerState<CassetteScreen> createState() => _CassetteScreenState();
}

class _CassetteScreenState extends ConsumerState<CassetteScreen> with SingleTickerProviderStateMixin {
  late Ticker _reelTicker;
  double _reelAngle = 0.0;

  @override
  void initState() {
    super.initState();
    _reelTicker = createTicker((elapsed) {
      final playerState = ref.read(playerProvider);
      if (playerState.isPlaying) {
        setState(() {
          _reelAngle = (_reelAngle + 0.05) % (2 * pi);
        });
      } else if (playerState.isRewinding) {
        setState(() {
          _reelAngle = (_reelAngle - 0.25) % (2 * pi);
        });
      } else if (playerState.isFastForwarding) {
        setState(() {
          _reelAngle = (_reelAngle + 0.25) % (2 * pi);
        });
      }
    });
    _reelTicker.start();
  }

  @override
  void dispose() {
    _reelTicker.dispose();
    super.dispose();
  }

  void _spinReelsForStep(bool isBackward) {
    final delta = isBackward ? -1.8 : 1.8;
    final startAngle = _reelAngle;
    final targetAngle = startAngle + delta;

    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    final anim = Tween<double>(begin: startAngle, end: targetAngle).animate(
      CurvedAnimation(parent: controller, curve: Curves.easeOutQuad),
    );
    anim.addListener(() {
      setState(() {
        _reelAngle = anim.value % (2 * pi);
      });
    });
    controller.forward().then((_) => controller.dispose());
  }

  void _showRecentTapesSheet(BuildContext context) {
    final recentTapes = ref.read(recentTapesProvider);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => RecentTapesSheet(
        tapes: recentTapes,
        onSelectTape: (tape) {
          ref.read(cassetteProvider.notifier).insertTapeAnimationAndLoad(tape);
        },
        onPickNewFile: () {
          ref.read(cassetteProvider.notifier).pickAndInsertTape();
        },
      ),
    );
  }

  void _showSettingsSheet(BuildContext context) {
    final settings = ref.read(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => SettingsSheet(
        settings: settings,
        onRewindStepChanged: (val) {
          settingsNotifier.setRewindStep(val);
          Navigator.pop(ctx);
        },
        onForwardStepChanged: (val) {
          settingsNotifier.setForwardStep(val);
          Navigator.pop(ctx);
        },
        onMechanicalSoundToggle: (val) {
          settingsNotifier.toggleMechanicalSound(val);
          setState(() {});
        },
        onHapticToggle: (val) {
          settingsNotifier.toggleHaptic(val);
          setState(() {});
        },
        onRememberPositionToggle: (val) {
          settingsNotifier.toggleRememberLastPosition(val);
          setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(playerProvider);
    final deckState = ref.watch(cassetteProvider);
    final settings = ref.watch(settingsProvider);
    final recentTapes = ref.watch(recentTapesProvider);

    final isTabletLandscape = ResponsiveLayout.isTabletLandscape(context);

    return Scaffold(
      backgroundColor: const Color(0xFFC7BBA2), // Warm vintage desk background
      body: SafeArea(
        child: Center(
          child: isTabletLandscape
              ? _buildTabletLandscapeLayout(context, playerState, deckState, settings, recentTapes)
              : _buildStandardLayout(context, playerState, deckState, settings),
        ),
      ),
    );
  }

  Widget _buildStandardLayout(
    BuildContext context,
    TapePlayerState playerState,
    dynamic deckState,
    dynamic settings,
  ) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: RetroTheme.casingGradient,
          border: Border.all(
            color: RetroTheme.casingBorder,
            width: 3.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              offset: const Offset(0, 8),
              blurRadius: 16,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: RetroTheme.casingLightBevel.withValues(alpha: 0.8),
              offset: const Offset(-2, -2),
              blurRadius: 2,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Top Header Area (Grill + Title + Star + LEDs)
                RetroHeader(
                  powerOn: true,
                  tapeOn: deckState.hasTape,
                  onSettingsTap: () => _showSettingsSheet(context),
                ),

                // 2. Cassette Deck Area (Chamber, 3D Door, Tape, Reels, Time)
                CassetteDeck(
                  deckState: deckState,
                  reelAngle: _reelAngle,
                  position: playerState.position,
                  duration: playerState.duration,
                  progress: playerState.progress,
                  onDoorTap: () {
                    ref.read(cassetteProvider.notifier).ejectOrOpenDoor();
                  },
                  onLongPress: () => _showRecentTapesSheet(context),
                  onSeekProgress: (ratio) {
                    ref.read(playerProvider.notifier).seekToProgress(ratio);
                  },
                  onPickTape: () {
                    ref.read(cassetteProvider.notifier).pickAndInsertTape();
                  },
                ),

                const SizedBox(height: 12),

                // 3. Primary Key Buttons (-3s, Play/Pause, +3s)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // -3초 Button (Clean 3-sec step rewind, spins reels backward)
                      RetroKeyButton(
                        iconWidget: const Icon(
                          Icons.fast_rewind_rounded,
                          size: 34,
                          color: RetroTheme.buttonIcon,
                        ),
                        label: '-${settings.rewindStepSeconds}초',
                        onPressed: () {
                          _spinReelsForStep(true); // Spins backwards (뒤로 회전)
                          ref.read(playerProvider.notifier).stepRewind();
                        },
                      ),

                      // 재생 / 일시정지 Button
                      RetroKeyButton(
                        iconWidget: Icon(
                          playerState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                          size: 38,
                          color: RetroTheme.buttonIcon,
                        ),
                        label: playerState.isPlaying ? '일시정지' : '재생',
                        isDepressed: playerState.isPlaying,
                        onPressed: () {
                          ref.read(playerProvider.notifier).togglePlayPause();
                        },
                      ),

                      // +3초 Button (Clean 3-sec step forward, spins reels forward)
                      RetroKeyButton(
                        iconWidget: const Icon(
                          Icons.fast_forward_rounded,
                          size: 34,
                          color: RetroTheme.buttonIcon,
                        ),
                        label: '+${settings.forwardStepSeconds}초',
                        onPressed: () {
                          _spinReelsForStep(false); // Spins forward (앞으로 회전)
                          ref.read(playerProvider.notifier).stepForward();
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // 4. 찍찍이 Big Auto-Rewind Bar (Hold to Rewind, Release to Play)
                AutoRewindBar(
                  isRewinding: playerState.isHoldingRewind,
                  onRewindStart: () {
                    ref.read(playerProvider.notifier).startContinuousRewind();
                  },
                  onRewindStop: () {
                    ref.read(playerProvider.notifier).stopContinuousRewindAndPlay();
                  },
                ),

                const SizedBox(height: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Tablet Landscape Two-Column Layout (Cassette unit on left, Tape Case Rack on right)
  Widget _buildTabletLandscapeLayout(
    BuildContext context,
    TapePlayerState playerState,
    dynamic deckState,
    dynamic settings,
    List<TapeModel> recentTapes,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Column: Cassette Player
          Flexible(
            flex: 6,
            child: _buildStandardLayout(context, playerState, deckState, settings),
          ),

          const SizedBox(width: 20),

          // Right Column: Retro Cassette Tape Rack (Tape Cases)
          Flexible(
            flex: 4,
            child: Container(
              height: 640,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFFDCD2BD),
                border: Border.all(color: RetroTheme.casingBorder, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    offset: const Offset(0, 6),
                    blurRadius: 10,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '테이프 보관함',
                        style: GoogleFonts.blackHanSans(
                          fontSize: 22,
                          color: RetroTheme.textTitle,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.file_upload, color: RetroTheme.textTitle),
                        onPressed: () {
                          ref.read(cassetteProvider.notifier).pickAndInsertTape();
                        },
                      ),
                    ],
                  ),
                  const Divider(color: RetroTheme.casingDarkBevel),
                  Expanded(
                    child: ListView.builder(
                      itemCount: recentTapes.length,
                      itemBuilder: (ctx, index) {
                        final tape = recentTapes[index];
                        final isCurrent = deckState.currentTape?.id == tape.id;
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: isCurrent ? RetroTheme.rewindBarTop.withValues(alpha: 0.15) : RetroTheme.buttonKeyTop,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isCurrent ? RetroTheme.rewindBarTop : RetroTheme.buttonKeyBevel,
                              width: 1.5,
                            ),
                          ),
                          child: ListTile(
                            leading: const Icon(Icons.album, color: RetroTheme.tapeBody),
                            title: Text(
                              tape.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.notoSansKr(
                                fontWeight: FontWeight.w700,
                                color: RetroTheme.textTitle,
                              ),
                            ),
                            subtitle: Text(
                              '${tape.duration.inMinutes}:${(tape.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                              style: GoogleFonts.spaceMono(fontSize: 12),
                            ),
                            trailing: isCurrent
                                ? const Chip(
                                    label: Text('삽입됨', style: TextStyle(fontSize: 11, color: Colors.white)),
                                    backgroundColor: RetroTheme.rewindBarTop,
                                    padding: EdgeInsets.zero,
                                  )
                                : const Icon(Icons.arrow_forward_ios, size: 14),
                            onTap: () {
                              ref.read(cassetteProvider.notifier).insertTapeAnimationAndLoad(tape);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
