import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../models/tape_model.dart';

class RecentTapesSheet extends StatelessWidget {
  final List<TapeModel> tapes;
  final ValueChanged<TapeModel> onSelectTape;
  final VoidCallback? onPickNewFile;

  const RecentTapesSheet({
    super.key,
    required this.tapes,
    required this.onSelectTape,
    this.onPickNewFile,
  });

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: RetroTheme.casingBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: RetroTheme.casingDarkBevel,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '최근 테이프',
                style: GoogleFonts.blackHanSans(
                  fontSize: 22,
                  color: RetroTheme.textTitle,
                  letterSpacing: 1.0,
                ),
              ),
              if (onPickNewFile != null)
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    onPickNewFile!();
                  },
                  icon: const Icon(Icons.file_upload, size: 18, color: RetroTheme.textTitle),
                  label: Text(
                    '새 MP3 열기',
                    style: GoogleFonts.notoSansKr(
                      color: RetroTheme.textTitle,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (tapes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: Center(
                child: Text(
                  '최근 사용한 테이프가 없습니다.',
                  style: GoogleFonts.notoSansKr(
                    color: RetroTheme.textMuted,
                    fontSize: 14,
                  ),
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: tapes.length,
                separatorBuilder: (_, _) => const Divider(
                  color: RetroTheme.casingDarkBevel,
                  height: 1,
                ),
                itemBuilder: (context, index) {
                  final tape = tapes[index];
                  final playedStr = _formatDuration(tape.lastPosition);
                  final totalStr = _formatDuration(tape.duration);

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    leading: Container(
                      width: 42,
                      height: 32,
                      decoration: BoxDecoration(
                        color: RetroTheme.tapeBody,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: RetroTheme.casingBorder, width: 1),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: RetroTheme.tapeReelWhite,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: RetroTheme.tapeReelWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    title: Text(
                      tape.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.notoSansKr(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: RetroTheme.textTitle,
                      ),
                    ),
                    subtitle: Text(
                      '$playedStr / $totalStr',
                      style: GoogleFonts.spaceMono(
                        fontSize: 12,
                        color: RetroTheme.textMuted,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.play_circle_fill_rounded,
                      color: RetroTheme.rewindBarTop,
                      size: 28,
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      onSelectTape(tape);
                    },
                  );
                },
              ),
            ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
