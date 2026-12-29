import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/responsive/responsive.dart';

void main() {
  group('ResponsiveMetrics', () {
    test('returns exact 1.0 scales and unchanged spacing at 390x844', () {
      const m = ResponsiveMetrics(
        size: Size(390, 844),
        viewPadding: EdgeInsets.only(top: 47, bottom: 34),
        viewInsets: EdgeInsets.zero,
        textScaler: TextScaler.noScaling,
      );

      expect(m.widthScale, 1.0);
      expect(m.heightScale, 1.0);
      expect(m.artScale, 1.0);
      expect(m.displayTextScale, 1.0);
      expect(m.contentWidth, 390.0);
      expect(m.sideMargin(20), 20.0);
      expect(m.vGap(24), 24.0);
      expect(m.art(120), 120.0);
      expect(m.isTabletOrFoldable, isFalse);
    });

    test('caps contentWidth at 430 and centers on tablets/foldables', () {
      const fold = ResponsiveMetrics(
        size: Size(673, 841),
        viewPadding: EdgeInsets.only(top: 24),
        viewInsets: EdgeInsets.zero,
        textScaler: TextScaler.noScaling,
      );
      expect(fold.isTabletOrFoldable, isTrue);
      expect(fold.contentWidth, 430.0);
      expect(fold.sideMargin(20), closeTo((673 - 430) / 2, 0.01));
      expect(fold.displayTextScale, 1.0);
    });

    test('clamps scales safely on SE1 (320x568) and Pro Max (430x932)', () {
      const se1 = ResponsiveMetrics(
        size: Size(320, 568),
        viewPadding: EdgeInsets.only(top: 20),
        viewInsets: EdgeInsets.zero,
        textScaler: TextScaler.linear(1.5),
      );
      expect(se1.widthScale, 0.85);
      expect(se1.heightScale, 0.76);
      expect(se1.artScale, 0.76);
      expect(se1.displayTextScale, 0.88);
      expect(se1.fixedChromeTextScaler.scale(10), closeTo(13.0, 0.01));

      const proMax = ResponsiveMetrics(
        size: Size(430, 932),
        viewPadding: EdgeInsets.only(top: 59, bottom: 34),
        viewInsets: EdgeInsets.zero,
        textScaler: TextScaler.noScaling,
      );
      expect(proMax.widthScale, 1.10);
      expect(proMax.artScale, lessThanOrEqualTo(1.10));
    });
  });
}
