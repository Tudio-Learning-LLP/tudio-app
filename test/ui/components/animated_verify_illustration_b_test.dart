import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/ui/components/animated_verify_illustration_b.dart';

void main() {
  group('VerifyB ambient math', () {
    test('satellite float stays within +/-4 px and +/-1.2 deg', () {
      const maxRad = 1.2 * math.pi / 180.0;
      for (var ms = 0; ms <= 60000; ms += 100) {
        final t = ms / 1000.0;
        expect(verifyBSatelliteDriftY(t).abs(), lessThanOrEqualTo(4.0 + 1e-9));
        expect(
          verifyBSatelliteRotationRad(t).abs(),
          lessThanOrEqualTo(maxRad + 1e-9),
        );
        expect(verifyBCheckBadgeDriftY(t).abs(), lessThanOrEqualTo(4.0 + 1e-9));
      }
    });

    test('orbit opacity stays within 0.55..0.90', () {
      for (var ms = 0; ms <= 60000; ms += 200) {
        expect(
          verifyBOrbitOpacity(ms / 1000.0),
          inInclusiveRange(0.55 - 1e-9, 0.90 + 1e-9),
        );
      }
    });

    test('shooting star opacity is strictly 0 during idle phase', () {
      final idle = verifyBShootingStarState(2.5, offsetSeconds: 0.0);
      expect(idle.isActive, isFalse);
      expect(idle.opacity, 0.0);

      final active = verifyBShootingStarState(0.45, offsetSeconds: 0.0);
      expect(active.isActive, isTrue);
      expect(active.opacity, 1.0);
    });

    test('celebrate pulse peaks at 1.12 and starts/ends at 1.0', () {
      expect(verifyBCelebrateScale(0.0), closeTo(1.0, 1e-6));
      expect(verifyBCelebrateScale(0.5), closeTo(1.12, 1e-6));
      expect(verifyBCelebrateScale(1.0), closeTo(1.0, 1e-6));
    });
  });

  group('AnimatedVerifyIllustrationB widget', () {
    testWidgets('reduced motion starts zero tickers and keeps box rect', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 310,
                  child: AnimatedVerifyIllustrationB(
                    key: ValueKey('v2-otp-illustration'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(tester.binding.transientCallbackCount, 0);
      final rect = tester.getRect(
        find.byKey(const ValueKey('v2-otp-illustration')),
      );
      expect(rect.width, closeTo(310, 1.0));
      expect(rect.height, closeTo(225, 1.0));
    });

    testWidgets('entrance completes, ambient loops, dispose leaves no leak', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 310,
                child: AnimatedVerifyIllustrationB(
                  key: ValueKey('v2-otp-illustration'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('celebrate false -> true triggers one pulse without errors', (
      tester,
    ) async {
      Widget buildApp(bool celebrate) {
        return MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 310,
                child: AnimatedVerifyIllustrationB(celebrate: celebrate),
              ),
            ),
          ),
        );
      }

      await tester.pumpWidget(buildApp(false));
      await tester.pump(const Duration(milliseconds: 1000));

      await tester.pumpWidget(buildApp(true));
      await tester.pump(const Duration(milliseconds: 175));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  });
}
