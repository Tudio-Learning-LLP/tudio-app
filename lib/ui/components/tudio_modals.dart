import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `modal-standard` & `modal-alert` (`10211027291994324882`).
class TudioDialogCard extends StatelessWidget {
  const TudioDialogCard({
    super.key,
    required this.title,
    required this.body,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
    this.subtitle,
    this.usePrimaryConfirm = false,
  });

  final String title;
  final String? subtitle;
  final String body;
  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final bool usePrimaryConfirm;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: TudioColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: TudioRadius.xlAll,
        side: BorderSide(color: TudioColors.outlineSubtle),
      ),
      child: Padding(
        padding: const EdgeInsets.all(TudioSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TudioTypography.titleLg()),
            if (subtitle != null) ...[
              const SizedBox(height: TudioSpacing.xs),
              Text(subtitle!, style: TudioTypography.bodySm()),
            ],
            const SizedBox(height: TudioSpacing.md),
            Text(body, style: TudioTypography.bodyMd()),
            const SizedBox(height: TudioSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    backgroundColor: TudioColors.surfacePill,
                    foregroundColor: TudioColors.onSurfacePill,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(cancelLabel, style: TudioTypography.labelLg()),
                ),
                const SizedBox(width: TudioSpacing.md),
                ElevatedButton(
                  onPressed: onConfirm,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    backgroundColor: usePrimaryConfirm
                        ? TudioColors.primary
                        : TudioColors.accent,
                    foregroundColor: usePrimaryConfirm
                        ? TudioColors.onPrimary
                        : TudioColors.onAccent,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    confirmLabel,
                    style: TudioTypography.labelLg().copyWith(
                      color: usePrimaryConfirm
                          ? TudioColors.onPrimary
                          : TudioColors.onAccent,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
