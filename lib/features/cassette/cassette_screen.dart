import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/theme.dart';
import '../../app/responsive.dart';
import '../../models/player_state.dart';
import '../../models/tape_model.dart';
import '../../models/word_timing.dart';
import '../../providers/player_provider.dart';
import '../../providers/cassette_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/recent_tapes_provider.dart';
import '../../providers/word_analysis_provider.dart';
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
        onBackendUrlChanged: (url) {
          settingsNotifier.setBackendUrl(url);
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
    final wordState = ref.watch(wordAnalysisProvider);

    final isTabletLandscape = ResponsiveLayout.isTabletLandscape(context);

    return Scaffold(
      backgroundColor: const Color(0xFFC7BBA2), // Warm vintage desk background
      body: SafeArea(
        child: Center(
          child: isTabletLandscape
              ? _buildTabletLandscapeLayout(context, playerState, deckState, settings, recentTapes, wordState)
              : _buildStandardLayout(context, playerState, deckState, settings, wordState),
        ),
      ),
    );
  }

  Widget _buildStandardLayout(
    BuildContext context,
    TapePlayerState playerState,
    dynamic deckState,
    dynamic settings,
    WordAnalysisState wordState,
  ) {
    final isWordMode = wordState.isWordMode && wordState.isAnalyzed;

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

                const SizedBox(height: 8),

                // 2-1. Word Analysis STT Bar / Status Panel
                _buildWordAnalysisBar(context, deckState, wordState),

                const SizedBox(height: 8),

                // 3. Primary Key Buttons (-3s or Previous Word, Play/Pause, +3s or Next Word)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Left Button (-3초 or 이전 단어)
                      RetroKeyButton(
                        iconWidget: Icon(
                          isWordMode ? Icons.skip_previous_rounded : Icons.fast_rewind_rounded,
                          size: 34,
                          color: isWordMode ? RetroTheme.rewindBarTop : RetroTheme.buttonIcon,
                        ),
                        label: isWordMode ? '이전 단어' : '-${settings.rewindStepSeconds}초',
                        onPressed: () {
                          _spinReelsForStep(true);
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

                      // Right Button (+3초 or 다음 단어)
                      RetroKeyButton(
                        iconWidget: Icon(
                          isWordMode ? Icons.skip_next_rounded : Icons.fast_forward_rounded,
                          size: 34,
                          color: isWordMode ? RetroTheme.rewindBarTop : RetroTheme.buttonIcon,
                        ),
                        label: isWordMode ? '다음 단어' : '+${settings.forwardStepSeconds}초',
                        onPressed: () {
                          _spinReelsForStep(false);
                          ref.read(playerProvider.notifier).stepForward();
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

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

  Widget _buildWordAnalysisBar(
    BuildContext context,
    dynamic deckState,
    WordAnalysisState wordState,
  ) {
    if (!deckState.hasTape) {
      return const SizedBox.shrink();
    }

    final currentTape = deckState.currentTape as TapeModel?;
    if (currentTape == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: RetroTheme.buttonKeyBase.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: RetroTheme.casingDarkBevel.withValues(alpha: 0.6),
            width: 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Left: Status / Action Button
            if (wordState.status == WordAnalysisStatus.none || wordState.status == WordAnalysisStatus.failed)
              InkWell(
                onTap: () {
                  ref.read(wordAnalysisProvider.notifier).requestAnalysis(currentTape);
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: RetroTheme.rewindBarTop,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        offset: const Offset(0, 1),
                        blurRadius: 1,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        wordState.status == WordAnalysisStatus.failed ? '단어분리 재시도' : '단어 분리 STT',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (wordState.isAnalyzing)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2, color: RetroTheme.rewindBarTop),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '단어 분리 분석 중...',
                    style: GoogleFonts.notoSansKr(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: RetroTheme.textTitle,
                    ),
                  ),
                ],
              )
            else if (wordState.isAnalyzed)
              InkWell(
                onTap: () {
                  ref.read(wordAnalysisProvider.notifier).toggleWordMode();
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: wordState.isWordMode ? RetroTheme.rewindBarTop : Colors.grey[400],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        wordState.isWordMode ? Icons.check_circle : Icons.circle_outlined,
                        size: 13,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        wordState.isWordMode ? '단어 모드 ON' : '단어 모드 OFF',
                        style: GoogleFonts.notoSansKr(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Right: Word counter or error text
            if (wordState.status == WordAnalysisStatus.failed)
              Expanded(
                child: Text(
                  wordState.errorMessage ?? '서버 연결 확인',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontSize: 10.5, color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
              )
            else if (wordState.isAnalyzed && wordState.currentWord != null)
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        '"${wordState.currentWord!.text}"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.sourceSerif4(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: RetroTheme.textTitle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${wordState.currentWordIndex + 1}/${wordState.totalWords}',
                      style: GoogleFonts.spaceMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: RetroTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Tablet Landscape Two-Column Layout
  Widget _buildTabletLandscapeLayout(
    BuildContext context,
    TapePlayerState playerState,
    dynamic deckState,
    dynamic settings,
    List<TapeModel> recentTapes,
    WordAnalysisState wordState,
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
            child: _buildStandardLayout(context, playerState, deckState, settings, wordState),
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
