import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `input-field-icon` (`10211027291994324882`):
/// `h-12` (48px), `px-4`, `rounded-full`, `bg-surface-card` + `outline-subtle`.
class TudioSearchField extends StatelessWidget {
  const TudioSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onSubmitted: onSubmitted,
        style: TudioTypography.bodyMd(),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TudioTypography.bodyMd().copyWith(
            color: TudioColors.onSurfaceMuted,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: TudioColors.primary,
            size: 20,
          ),
          filled: true,
          fillColor: TudioColors.surfaceCard,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: TudioSpacing.lg,
            vertical: TudioSpacing.md,
          ),
          border: const OutlineInputBorder(
            borderRadius: TudioRadius.fullAll,
            borderSide: BorderSide(color: TudioColors.outlineSubtle),
          ),
          enabledBorder: const OutlineInputBorder(
            borderRadius: TudioRadius.fullAll,
            borderSide: BorderSide(color: TudioColors.outlineSubtle),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: TudioRadius.fullAll,
            borderSide: BorderSide(color: TudioColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}
