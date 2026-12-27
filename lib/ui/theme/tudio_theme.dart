import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';
import '../tokens/tudio_spacing.dart';
import '../typography/tudio_typography.dart';

/// Isolated theme for the `newDesign` variant (Stitch `10211027291994324882`).
abstract final class TudioTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme.light(
      primary: TudioColors.primary,
      secondary: TudioColors.accent,
      onSecondary: TudioColors.onAccent,
      surface: TudioColors.surface,
      onSurface: TudioColors.onSurface,
      error: TudioColors.error,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: TudioColors.surface,
      fontFamily: 'Inter',
      textTheme: TextTheme(
        headlineLarge: TudioTypography.headlineLg(),
        headlineMedium: TudioTypography.headlineMd(),
        titleLarge: TudioTypography.titleLg(),
        titleMedium: TudioTypography.titleMd(),
        bodyLarge: TudioTypography.bodyMd(),
        bodyMedium: TudioTypography.bodySm(),
        labelLarge: TudioTypography.labelLg(),
        labelMedium: TudioTypography.labelMd(),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: TudioColors.surface,
        foregroundColor: TudioColors.onSurface,
        elevation: 0,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 54),
          backgroundColor: TudioColors.accent,
          foregroundColor: TudioColors.onAccent,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: TudioColors.surfaceCard,
        border: OutlineInputBorder(
          borderRadius: TudioRadius.mdAll,
          borderSide: BorderSide(color: TudioColors.outlineSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: TudioRadius.mdAll,
          borderSide: BorderSide(color: TudioColors.outlineSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: TudioRadius.mdAll,
          borderSide: BorderSide(color: TudioColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
