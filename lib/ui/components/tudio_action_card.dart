import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `card-action` (`10211027291994324882`):
/// `bg-primary` (`#163CCB`), `rounded-xl` (24px), `p-20`, uppercase `label-sm`,
/// `headline-md` title, and `h-10` `bg-accent` (`#CEFA45`) pill CTA.
class TudioActionCard extends StatelessWidget {
  const TudioActionCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.ctaLabel,
    required this.onTap,
    this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String ctaLabel;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(TudioSpacing.xl),
      decoration: const BoxDecoration(
        color: TudioColors.primary,
        borderRadius: TudioRadius.xlAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: TudioTypography.labelSm().copyWith(
              color: TudioColors.onPrimary.withValues(alpha: 0.9),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: TudioSpacing.xs),
          Text(
            title,
            style: TudioTypography.headlineMd().copyWith(
              color: TudioColors.onPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: TudioSpacing.xs),
            Text(
              subtitle!,
              style: TudioTypography.bodySm().copyWith(
                color: TudioColors.onPrimary.withValues(alpha: 0.85),
              ),
            ),
          ],
          const SizedBox(height: TudioSpacing.lg),
          SizedBox(
            height: 40,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: TudioColors.accent,
                foregroundColor: TudioColors.onAccent,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: const StadiumBorder(),
              ),
              child: Text(
                ctaLabel,
                style: TudioTypography.labelMd().copyWith(
                  color: TudioColors.onAccent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
