import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'responsive_metrics.dart';

/// Constraint-aware illustration wrapper for both SVG and PNG assets.
///
/// Scales by [ResponsiveMetrics.artScale] (exact `1.0` at `390x844`), caps
/// growth at `1.10x`, preserves aspect ratio via [BoxFit.contain], and passes
/// DPR-aware `cacheWidth` + [FilterQuality.medium] for PNG assets.
class ResponsiveIllustration extends StatelessWidget {
  const ResponsiveIllustration.svg({
    super.key,
    required this.assetPath,
    required this.designSize,
    this.maxScale = ResponsiveMetrics.maxWidthScale,
    this.minScale = 0.76,
    this.alignment = Alignment.center,
    this.semanticsLabel,
  }) : isSvg = true;

  const ResponsiveIllustration.png({
    super.key,
    required this.assetPath,
    required this.designSize,
    this.maxScale = ResponsiveMetrics.maxWidthScale,
    this.minScale = 0.76,
    this.alignment = Alignment.center,
    this.semanticsLabel,
  }) : isSvg = false;

  final String assetPath;
  final Size designSize;
  final double maxScale;
  final double minScale;
  final Alignment alignment;
  final String? semanticsLabel;
  final bool isSvg;

  @override
  Widget build(BuildContext context) {
    final metrics = ResponsiveMetrics.of(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final clampedScale = metrics.artScale.clamp(minScale, maxScale);

    return LayoutBuilder(
      builder: (context, constraints) {
        var targetW = designSize.width * clampedScale;
        var targetH = designSize.height * clampedScale;

        if (constraints.hasBoundedWidth && targetW > constraints.maxWidth) {
          final factor = constraints.maxWidth / targetW;
          targetW *= factor;
          targetH *= factor;
        }
        if (constraints.hasBoundedHeight && targetH > constraints.maxHeight) {
          final factor = constraints.maxHeight / targetH;
          targetW *= factor;
          targetH *= factor;
        }

        final safeW = math.max(0.0, targetW);
        final safeH = math.max(0.0, targetH);

        final child = isSvg
            ? SvgPicture.asset(
                assetPath,
                alignment: alignment,
                semanticsLabel: semanticsLabel,
              )
            : Image.asset(
                assetPath,
                fit: BoxFit.contain,
                alignment: alignment,
                cacheWidth: safeW > 0 ? (safeW * dpr).round() : null,
                semanticLabel: semanticsLabel,
                excludeFromSemantics: semanticsLabel == null,
              );

        return SizedBox(width: safeW, height: safeH, child: child);
      },
    );
  }
}
