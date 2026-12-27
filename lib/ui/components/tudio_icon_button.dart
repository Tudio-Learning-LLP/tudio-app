import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../typography/tudio_typography.dart';

/// Stitch `button-icon` (`10211027291994324882`):
/// `40x40` circle in `bg-surface-pill` (`#EFEFF9`).
class TudioIconButton extends StatelessWidget {
  const TudioIconButton({
    super.key,
    required this.icon,
    required this.semanticsLabel,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticsLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: SizedBox(
        width: 40,
        height: 40,
        child: IconButton(
          onPressed: onPressed,
          tooltip: semanticsLabel,
          padding: EdgeInsets.zero,
          style: IconButton.styleFrom(
            backgroundColor: TudioColors.surfacePill,
            foregroundColor: TudioColors.onSurfacePill,
            shape: const CircleBorder(),
          ),
          icon: Icon(icon, size: 20),
        ),
      ),
    );
  }
}

/// Stitch `button-with-icon` (`10211027291994324882`):
/// `h-10` (40px), `px-4` (16px), `rounded-full`, `bg-primary` (`#163CCB`).
class TudioIconPillButton extends StatelessWidget {
  const TudioIconPillButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: TudioColors.primary,
          foregroundColor: TudioColors.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: const StadiumBorder(),
        ),
        icon: Icon(icon, size: 18, color: TudioColors.onPrimary),
        label: Text(
          label,
          style: TudioTypography.labelMd().copyWith(
            color: TudioColors.onPrimary,
          ),
        ),
      ),
    );
  }
}
