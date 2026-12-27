import 'package:material_ui/material_ui.dart';

import '../tokens/tudio_colors.dart';

/// Typography scale for Stitch `10211027291994324882` ("Kerala Study App").
abstract final class TudioTypography {
  static const String _latinFont = 'Inter';
  static const String _malayalamFont = 'NotoSansMalayalam';

  static TextStyle displayLg({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 32,
    height: 34 / 32,
    fontWeight: FontWeight.w800,
    letterSpacing: malayalam ? 0 : -0.75,
    color: TudioColors.onSurface,
  );

  static TextStyle headlineLg({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 28,
    height: 32 / 28,
    fontWeight: FontWeight.w800,
    letterSpacing: malayalam ? 0 : -0.6,
    color: TudioColors.onSurface,
  );

  static TextStyle headlineMd({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 22,
    height: 26 / 22,
    fontWeight: FontWeight.w800,
    letterSpacing: malayalam ? 0 : -0.4,
    color: TudioColors.onSurface,
  );

  static TextStyle titleLg({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w700,
    letterSpacing: malayalam ? 0 : -0.2,
    color: TudioColors.onSurface,
  );

  static TextStyle titleMd({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 16,
    height: 22 / 16,
    fontWeight: FontWeight.w700,
    letterSpacing: malayalam ? 0 : -0.1,
    color: TudioColors.onSurface,
  );

  static TextStyle bodyMd({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    color: TudioColors.onSurface,
  );

  static TextStyle bodySm({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 13,
    height: 18 / 13,
    fontWeight: FontWeight.w500,
    color: TudioColors.onSurfaceMuted,
  );

  static TextStyle labelLg({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 15,
    height: 20 / 15,
    fontWeight: FontWeight.w700,
    color: TudioColors.onSurface,
  );

  static TextStyle labelMd({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w700,
    letterSpacing: malayalam ? 0 : 0.4,
    color: TudioColors.onSurface,
  );

  static TextStyle labelSm({bool malayalam = false}) => TextStyle(
    fontFamily: malayalam ? _malayalamFont : _latinFont,
    fontSize: 12,
    height: 14 / 12,
    fontWeight: FontWeight.w600,
    letterSpacing: malayalam ? 0 : 0.3,
    color: TudioColors.onSurfaceMuted,
  );
}
