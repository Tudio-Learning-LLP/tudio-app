import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `chip-action` / `chip-filter-selected` (`10211027291994324882`):
/// `h-9` (36px), `px-4` (16px), `rounded-full`.
class TudioFilterChip extends StatelessWidget {
  const TudioFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? TudioColors.primary : TudioColors.surfacePill,
      borderRadius: TudioRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: TudioRadius.fullAll,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: TudioSpacing.lg),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TudioTypography.labelMd().copyWith(
              color: selected
                  ? TudioColors.onPrimary
                  : TudioColors.onSurfacePill,
            ),
          ),
        ),
      ),
    );
  }
}

/// Stitch `chip-input` (`10211027291994324882`):
/// `h-9` (36px), `rounded-full`, `bg-surface-blue-soft` with remove button.
class TudioInputChip extends StatelessWidget {
  const TudioInputChip({
    super.key,
    required this.label,
    required this.onRemove,
  });

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.only(left: 16, right: 10),
      decoration: const BoxDecoration(
        color: TudioColors.surfaceBlueSoft,
        borderRadius: TudioRadius.fullAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TudioTypography.labelMd().copyWith(
              color: TudioColors.primary,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onRemove,
            customBorder: const CircleBorder(),
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: TudioColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close,
                size: 14,
                color: TudioColors.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch `chip-with-icon` (`10211027291994324882`):
/// `h-9` (36px), `rounded-full`, `bg-surface-card` + `border-outline-subtle`.
class TudioIconChip extends StatelessWidget {
  const TudioIconChip({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: TudioColors.surfaceCard,
      shape: const StadiumBorder(
        side: BorderSide(color: TudioColors.outlineSubtle),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: TudioSpacing.lg),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: TudioColors.primary),
              const SizedBox(width: 6),
              Text(label, style: TudioTypography.labelMd()),
            ],
          ),
        ),
      ),
    );
  }
}
