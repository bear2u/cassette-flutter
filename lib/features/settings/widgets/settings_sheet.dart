import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../models/settings_model.dart';

class SettingsSheet extends StatefulWidget {
  final SettingsModel settings;
  final ValueChanged<int> onRewindStepChanged;
  final ValueChanged<int> onForwardStepChanged;
  final ValueChanged<bool> onMechanicalSoundToggle;
  final ValueChanged<bool> onHapticToggle;
  final ValueChanged<bool> onRememberPositionToggle;
  final ValueChanged<String>? onBackendUrlChanged;

  const SettingsSheet({
    super.key,
    required this.settings,
    required this.onRewindStepChanged,
    required this.onForwardStepChanged,
    required this.onMechanicalSoundToggle,
    required this.onHapticToggle,
    required this.onRememberPositionToggle,
    this.onBackendUrlChanged,
  });

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: widget.settings.backendUrl);
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: RetroTheme.casingBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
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

            // Title
            Text(
              '찍찍이 설정',
              style: GoogleFonts.blackHanSans(
                fontSize: 22,
                color: RetroTheme.textTitle,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 16),

            // Rewind Step
            _buildStepSelector(
              title: '되감기 시간 (◀◀)',
              currentValue: widget.settings.rewindStepSeconds,
              options: const [2, 3, 5, 10],
              onSelected: widget.onRewindStepChanged,
            ),
            const SizedBox(height: 14),

            // Forward Step
            _buildStepSelector(
              title: '앞으로 시간 (▶▶)',
              currentValue: widget.settings.forwardStepSeconds,
              options: const [2, 3, 5, 10],
              onSelected: widget.onForwardStepChanged,
            ),
            const SizedBox(height: 14),

            const Divider(color: RetroTheme.casingDarkBevel, height: 1),
            const SizedBox(height: 8),

            // Mechanical Sound
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '카세트 기계음 (클릭/도어)',
                style: GoogleFonts.notoSansKr(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: RetroTheme.textTitle,
                ),
              ),
              subtitle: Text(
                '버튼 및 테이프 조작 시 아날로그 기계음 재생',
                style: GoogleFonts.notoSansKr(
                  fontSize: 12,
                  color: RetroTheme.textMuted,
                ),
              ),
              value: widget.settings.mechanicalSound,
              activeThumbColor: Colors.white,
              activeTrackColor: RetroTheme.rewindBarTop,
              onChanged: widget.onMechanicalSoundToggle,
            ),

            // Haptics
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '진동 피드백 (Haptic)',
                style: GoogleFonts.notoSansKr(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: RetroTheme.textTitle,
                ),
              ),
              subtitle: Text(
                '버튼 클릭 및 되감기 시 손맛 진동',
                style: GoogleFonts.notoSansKr(
                  fontSize: 12,
                  color: RetroTheme.textMuted,
                ),
              ),
              value: widget.settings.hapticEnabled,
              activeThumbColor: Colors.white,
              activeTrackColor: RetroTheme.rewindBarTop,
              onChanged: widget.onHapticToggle,
            ),

            // Remember Position
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '마지막 재생 위치 기억',
                style: GoogleFonts.notoSansKr(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: RetroTheme.textTitle,
                ),
              ),
              subtitle: Text(
                '테이프를 다시 넣을 때 이전 듣던 곳에서 복원',
                style: GoogleFonts.notoSansKr(
                  fontSize: 12,
                  color: RetroTheme.textMuted,
                ),
              ),
              value: widget.settings.rememberLastPosition,
              activeThumbColor: Colors.white,
              activeTrackColor: RetroTheme.rewindBarTop,
              onChanged: widget.onRememberPositionToggle,
            ),

            const Divider(color: RetroTheme.casingDarkBevel, height: 1),
            const SizedBox(height: 12),

            // Backend STT Server URL
            Text(
              '단어 분리 STT 백엔드 서버 URL',
              style: GoogleFonts.notoSansKr(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: RetroTheme.textTitle,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _urlCtrl,
                    style: GoogleFonts.spaceMono(fontSize: 13, color: RetroTheme.textTitle),
                    decoration: InputDecoration(
                      hintText: 'http://127.0.0.1:8000',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.7),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: RetroTheme.casingDarkBevel),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: RetroTheme.rewindBarTop,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () {
                    widget.onBackendUrlChanged?.call(_urlCtrl.text);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('백엔드 서버 주소가 저장되었습니다.')),
                    );
                  },
                  child: const Text('저장'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStepSelector({
    required String title,
    required int currentValue,
    required List<int> options,
    required ValueChanged<int> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.notoSansKr(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: RetroTheme.textTitle,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: options.map((sec) {
            final isSelected = sec == currentValue;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3.0),
                child: InkWell(
                  onTap: () => onSelected(sec),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? RetroTheme.rewindBarTop : RetroTheme.buttonKeyTop,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? RetroTheme.rewindBarBorder : RetroTheme.buttonKeyBevel,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '$sec초',
                        style: GoogleFonts.notoSansKr(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: isSelected ? Colors.white : RetroTheme.buttonLabel,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
