import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../typography/tudio_typography.dart';

/// Stitch `button-primary` (`10211027291994324882`):
/// `h-14` (56px), `rounded-full`, `bg-accent` (`#CEFA45`), centered label
/// with trailing `arrow_forward` icon at `right: 24px`.
class TudioPrimaryButton extends StatelessWidget {
  const TudioPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon = Icons.arrow_forward,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: TudioColors.accent,
          foregroundColor: TudioColors.onAccent,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: const StadiumBorder(),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: Text(
                label,
                style: TudioTypography.labelLg().copyWith(
                  color: TudioColors.onAccent,
                ),
              ),
            ),
            if (trailingIcon != null)
              Align(
                alignment: Alignment.centerRight,
                child: Icon(
                  trailingIcon,
                  size: 20,
                  color: TudioColors.onAccent,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
