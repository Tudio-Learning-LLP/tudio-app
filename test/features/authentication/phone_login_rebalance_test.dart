import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/features/authentication/presentation/screens/phone_login_screen.dart';

import '../../support/device_matrix.dart';

void main() {
  group('LoginLayout balance math', () {
    test('splits free space 50/50 on iPhone 15 390x844', () {
      final plan = LoginLayout.compute(
        availableHeight: 844 - 47 - 34,
        isKeyboardOpen: false,
      );
      expect(plan.topGap, closeTo(plan.bottomGap, 1.0));
      expect(plan.topGap, greaterThanOrEqualTo(12));
    });

    test('distributes extra space to section gaps on tall phones', () {
      final tall = LoginLayout.compute(
        availableHeight: 900,
        isKeyboardOpen: false,
      );
      expect(
        tall.gapSubtitleToLabel,
        greaterThan(LoginLayout.gapSubtitleToLabel),
      );
      expect(tall.topGap, closeTo(tall.bottomGap, 8.0));
      expect(
        tall.heroHeight,
        lessThanOrEqualTo(LoginLayout.designHeroHeight * 1.10),
      );
    });

    test('activates density L1/L2 on short screens (<= 700 / <= 640)', () {
      final short = LoginLayout.compute(
        availableHeight: 647,
        isKeyboardOpen: false,
      );
      expect(short.densityLevel, 1);

      final veryShort = LoginLayout.compute(
        availableHeight: 548,
        isKeyboardOpen: false,
      );
      expect(veryShort.densityLevel, 2);
      expect(
        veryShort.heroHeight,
        closeTo(LoginLayout.designHeroHeight * LoginLayout.minHeroFactor, 0.01),
      );
    });
  });

  group('PhoneLoginScreen device matrix', () {
    for (final device in kDeviceMatrix) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets(
          'renders without overflow at ${device.name} (scale $scale)',
          (tester) async {
            await pumpAtDevice(
              tester,
              device,
              const PhoneLoginScreen(),
              textScale: scale,
            );
            expect(tester.takeException(), isNull);

            final cta = tester.getRect(
              find.byKey(const ValueKey('v2-login-continue')),
            );
            expect(cta.width, lessThanOrEqualTo(430));
          },
        );
      }
    }

    testWidgets('balances free space within 40-60% at 390x844', (tester) async {
      final iphone15 = kDeviceMatrix.firstWhere(
        (d) => d.name == 'iPhone 15 390x844',
      );
      await pumpAtDevice(tester, iphone15, const PhoneLoginScreen());

      final heroRect = tester.getRect(
        find.byKey(const ValueKey('v2-login-illustration')),
      );
      final termsRect = tester.getRect(
        find.byKey(const ValueKey('v2-login-terms')),
      );
      final topGap = heroRect.top - iphone15.paddingTop;
      final bottomGap =
          (iphone15.size.height - iphone15.paddingBottom) - termsRect.bottom;
      expect(topGap, greaterThanOrEqualTo(12));
      expect((topGap - bottomGap).abs(), lessThanOrEqualTo(16));
    });
  });
}
