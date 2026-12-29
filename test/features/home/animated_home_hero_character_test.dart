import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/features/home/presentation/widgets/animated_home_hero_character.dart';

void main() {
  group('HomeHero character motion math', () {
    test('breathing stays within declared limits', () {
      for (var ms = 0; ms <= 10000; ms += 100) {
        final t = ms / 1000.0;
        expect(homeHeroBreathBodyY(t), inInclusiveRange(0.0, 2.0 + 1e-9));
        final head = homeHeroBreathHeadState(t);
        expect(head.y, inInclusiveRange(0.0, 3.0 + 1e-9));
        expect(
          head.angleRad.abs(),
          lessThanOrEqualTo(0.8 * math.pi / 180.0 + 1e-9),
        );
      }
    });

    test(
      'groove stays within declared limits and returns to 0 during rest',
      () {
        expect(homeHeroGrooveEnvelope(5.5), 0.0);
        final restHead = homeHeroGrooveHeadState(5.5);
        expect(restHead.y, 0.0);
        expect(restHead.angleRad, 0.0);

        for (var ms = 0; ms <= 4200; ms += 50) {
          final head = homeHeroGrooveHeadState(ms / 1000.0);
          expect(head.y, inInclusiveRange(0.0, 4.0 + 1e-9));
          expect(
            head.angleRad,
            inInclusiveRange(0.0, 2.5 * math.pi / 180.0 + 1e-9),
          );
        }
      },
    );

    test('star twinkle and orbit sway stay within declared limits', () {
      for (var ms = 0; ms <= 10000; ms += 100) {
        final star = homeHeroStarState(ms / 1000.0);
        expect(star.opacity, inInclusiveRange(0.5 - 1e-9, 1.0 + 1e-9));
        expect(star.scale, inInclusiveRange(0.85 - 1e-9, 1.12 + 1e-9));
        expect(
          homeHeroOrbitSwayRad(ms / 1000.0).abs(),
          lessThanOrEqualTo(3.0 * math.pi / 180.0 + 1e-9),
        );
      }
    });
  });

  group('AnimatedHomeHeroCharacter widget', () {
    testWidgets('reduced motion starts zero tickers and keeps exact rect', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Center(
                child: AnimatedHomeHeroCharacter(
                  key: ValueKey('v2-home-illustration'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);

      final rect = tester.getRect(
        find.byKey(const ValueKey('v2-home-illustration')),
      );
      expect(rect.width, closeTo(115, 0.5));
      expect(rect.height, closeTo(135, 0.5));
    });

    testWidgets('tap triggers reaction without swallowing card onTap', (
      tester,
    ) async {
      var cardTaps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: GestureDetector(
                onTap: () => cardTaps++,
                child: const AnimatedHomeHeroCharacter(
                  key: ValueKey('v2-home-illustration'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('v2-home-illustration')));
      await tester.pump(const Duration(milliseconds: 200));
      expect(cardTaps, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
