import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `card-elevated` (`10211027291994324882`):
/// `bg-surface-card`, `1px` `outline-subtle`, `rounded-lg` (20px), `p-16`.
class TudioElevatedCard extends StatelessWidget {
  const TudioElevatedCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
  });

  final String title;
  final String subtitle;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(TudioSpacing.lg),
      decoration: BoxDecoration(
        color: TudioColors.surfaceCard,
        borderRadius: TudioRadius.lgAll,
        border: Border.all(color: TudioColors.outlineSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TudioTypography.titleMd()),
          Text(subtitle, style: TudioTypography.bodySm()),
          const SizedBox(height: TudioSpacing.sm),
          Text(body, style: TudioTypography.bodyMd()),
        ],
      ),
    );
  }
}
