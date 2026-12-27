import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `audio-player-voice-option` (`10211027291994324882`):
/// `bg-surface-blue-soft` when selected (`border-primary`), `44x44` primary
/// circle icon, `title-md` + `body-sm`, and trailing `check_circle`.
class TudioVoiceOption extends StatelessWidget {
  const TudioVoiceOption({
    super.key,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? TudioColors.surfaceBlueSoft : TudioColors.surfaceCard,
      shape: RoundedRectangleBorder(
        borderRadius: TudioRadius.lgAll,
        side: BorderSide(
          color: selected ? TudioColors.primary : TudioColors.outlineSubtle,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(TudioSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? TudioColors.primary
                      : TudioColors.surfacePill,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.record_voice_over,
                  size: 22,
                  color: selected ? TudioColors.onPrimary : TudioColors.primary,
                ),
              ),
              const SizedBox(width: TudioSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TudioTypography.titleMd()),
                    Text(subtitle, style: TudioTypography.bodySm()),
                  ],
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle,
                  color: TudioColors.primary,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
