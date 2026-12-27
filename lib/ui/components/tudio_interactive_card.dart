import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `card-interactive` (`10211027291994324882`):
/// `bg-surface-card`, `1px` `outline-subtle`, `rounded-lg` (20px), `p-16`,
/// `40x40` `rounded-md` (16px) pastel icon box, `title-md` + `body-sm`, chevron.
class TudioInteractiveCard extends StatelessWidget {
  const TudioInteractiveCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badgeColor,
    required this.onTap,
    this.icon,
    this.assetPath,
    this.malayalamTitle = false,
  });

  final String title;
  final String subtitle;
  final Color badgeColor;
  final VoidCallback onTap;
  final IconData? icon;
  final String? assetPath;
  final bool malayalamTitle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TudioColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: TudioRadius.lgAll,
        side: BorderSide(color: TudioColors.outlineSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.all(TudioSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                padding: assetPath != null
                    ? const EdgeInsets.all(TudioSpacing.sm)
                    : EdgeInsets.zero,
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: TudioRadius.mdAll,
                ),
                child: assetPath != null
                    ? Image.asset(
                        assetPath!,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => Icon(
                          icon ?? Icons.menu_book_outlined,
                          color: TudioColors.primary,
                          size: 20,
                        ),
                      )
                    : Icon(
                        icon ?? Icons.science_outlined,
                        color: TudioColors.primary,
                        size: 20,
                      ),
              ),
              const SizedBox(width: TudioSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TudioTypography.titleMd(malayalam: malayalamTitle),
                    ),
                    Text(subtitle, style: TudioTypography.bodySm()),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: TudioColors.onSurfaceMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
