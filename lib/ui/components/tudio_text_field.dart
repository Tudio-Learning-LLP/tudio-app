import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Stitch `input-field-text` (`10211027291994324882`):
/// `label-lg` above `h-14` (56px) `rounded-md` (16px) `bg-surface-card`
/// + optional helper `body-sm`.
class TudioTextField extends StatelessWidget {
  const TudioTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.helperText,
    this.prefixText,
    this.keyboardType,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? helperText;
  final String? prefixText;
  final TextInputType? keyboardType;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TudioTypography.labelLg()),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLength: maxLength,
          style: TudioTypography.bodyMd(),
          decoration: InputDecoration(
            hintText: hintText,
            prefixText: prefixText,
            filled: true,
            fillColor: TudioColors.surfaceCard,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: TudioSpacing.lg,
              vertical: TudioSpacing.lg,
            ),
            border: const OutlineInputBorder(
              borderRadius: TudioRadius.mdAll,
              borderSide: BorderSide(color: TudioColors.outline),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: TudioRadius.mdAll,
              borderSide: BorderSide(color: TudioColors.outline),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: TudioRadius.mdAll,
              borderSide: BorderSide(color: TudioColors.primary, width: 1.5),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(helperText!, style: TudioTypography.bodySm()),
        ],
      ],
    );
  }
}
