import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Shared responsive layout metrics anchored to the Figma reference viewport
/// (`390x844`, safe area `47` top / `34` bottom, text scale `1.0`).
///
/// HARD GUARANTEE: At `390x844`, [widthScale], [heightScale], [artScale], and
/// [displayTextScale] are all **exactly `1.0`**, so Figma-exact screens remain
/// byte-for-byte unchanged.
@immutable
class ResponsiveMetrics {
  const ResponsiveMetrics({
    required this.size,
    required this.viewPadding,
    required this.viewInsets,
    required this.textScaler,
  });

  factory ResponsiveMetrics.of(BuildContext context) {
    return ResponsiveMetrics(
      size: MediaQuery.sizeOf(context),
      viewPadding: MediaQuery.viewPaddingOf(context),
      viewInsets: MediaQuery.viewInsetsOf(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
  }

  static const double referenceWidth = 390.0;
  static const double referenceHeight = 844.0;
  static const double maxContentWidth = 430.0;
  static const double minHitTarget = 44.0;

  static const double minWidthScale = 0.85;
  static const double maxWidthScale = 1.10;
  static const double minHeightScale = 0.76;
  static const double maxHeightScale = 1.20;
  static const double minDisplayTextScale = 0.88;
  static const double minFixedChromeTextScale = 0.85;
  static const double maxFixedChromeTextScale = 1.30;

  final Size size;
  final EdgeInsets viewPadding;
  final EdgeInsets viewInsets;
  final TextScaler textScaler;

  double get width => size.width;
  double get height => size.height;

  double get availableWidth => math.max(0.0, width - viewPadding.horizontal);
  double get availableHeight =>
      math.max(0.0, height - viewPadding.vertical - viewInsets.bottom);

  bool get isKeyboardOpen => viewInsets.bottom > 0;
  bool get isTabletOrFoldable => width > maxContentWidth;

  double get widthScale =>
      (width / referenceWidth).clamp(minWidthScale, maxWidthScale);

  double get heightScale =>
      (height / referenceHeight).clamp(minHeightScale, maxHeightScale);

  double get artScale => math.min(widthScale, heightScale);

  /// Display headings may only shrink on narrow screens (`<= 1.0`).
  double get displayTextScale =>
      (width / referenceWidth).clamp(minDisplayTextScale, 1.0);

  /// Centered column width (`<= 430` on tablets/foldables).
  double get contentWidth => math.min(width, maxContentWidth);

  /// Side gutter preserving [designMargin] on phones and centering on tablets.
  double sideMargin(double designMargin) {
    final centeredMargin = (width - contentWidth) / 2.0;
    return math.max(designMargin, centeredMargin);
  }

  /// Vertically scaled spacing gap; returns exact [designPx] at `390x844`.
  double vGap(double designPx) {
    final factor = heightScale.clamp(0.70, 1.25);
    return designPx * factor;
  }

  /// Scaled illustration size; returns exact [designPx] at `390x844`.
  double art(double designPx) => designPx * artScale;

  /// Clamped [TextScaler] for fixed-height chrome (chips, nav pills, badges).
  TextScaler get fixedChromeTextScaler => textScaler.clamp(
    minScaleFactor: minFixedChromeTextScale,
    maxScaleFactor: maxFixedChromeTextScale,
  );
}
