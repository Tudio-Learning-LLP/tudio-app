import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/motion/motion.dart';

void main() {
  group('AppMotion springs', () {
    test('defines snappy, soft, and bouncy-lite spring descriptions', () {
      expect(AppMotion.springSnappy.stiffness, 520);
      expect(AppMotion.springSnappy.damping, 34);
      expect(AppMotion.springSoft.stiffness, 260);
      expect(AppMotion.springSoft.damping, 26);
      expect(AppMotion.springBouncyLite.stiffness, 380);
      expect(AppMotion.springBouncyLite.damping, 22);
    });
  });

  group('AppSpringBuilder', () {
    testWidgets('retargets smoothly mid-flight and settles at final target', (
      tester,
    ) async {
      double current = 0;
      Widget build(double target) => MaterialApp(
        home: Scaffold(
          body: AppSpringBuilder(
            target: target,
            initialValue: 0,
            builder: (_, value, _) {
              current = value;
              return Text(value.toStringAsFixed(2));
            },
          ),
        ),
      );

      await tester.pumpWidget(build(1.0));
      await tester.pump(const Duration(milliseconds: 60));
      expect(current, greaterThan(0.0));
      expect(current, lessThan(1.0));

      await tester.pumpWidget(build(0.0));
      await tester.pumpAndSettle();
      expect(current, closeTo(0.0, 0.01));
    });

    testWidgets('snaps instantly under reduced motion', (tester) async {
      double current = -1;
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: AppSpringBuilder(
                target: 5.0,
                initialValue: 0.0,
                builder: (_, value, _) {
                  current = value;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        ),
      );
      expect(current, 5.0);
      expect(tester.binding.transientCallbackCount, 0);
    });
  });

  group('AppSlidingPill', () {
    for (final slotCount in const [2, 3, 5]) {
      testWidgets('ends exactly under selected slot for $slotCount slots', (
        tester,
      ) async {
        const totalWidth = 300.0;
        const selected = 1;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: totalWidth,
                height: 48,
                child: AppSlidingPill(
                  slotCount: slotCount,
                  selectedIndex: selected,
                  color: Colors.blue,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final pillRect = tester.getRect(
          find.byKey(const ValueKey('app-sliding-pill')),
        );
        final expectedSlotW = totalWidth / slotCount;
        expect(pillRect.width, closeTo(expectedSlotW, 0.5));
        expect(pillRect.left, closeTo(selected * expectedSlotW, 0.5));
      });
    }
  });

  group('AppTextRoll', () {
    testWidgets('Semantics exposes only the final text', (tester) async {
      final handle = tester.ensureSemantics();
      Widget build(String text) => MaterialApp(
        home: Scaffold(body: AppTextRoll(text: text)),
      );

      await tester.pumpWidget(build('QUESTION 1 OF 3'));
      await tester.pumpWidget(build('QUESTION 2 OF 3'));
      await tester.pump(const Duration(milliseconds: 60));

      expect(
        tester.getSemantics(find.byType(AppTextRoll)),
        isSemantics(label: 'QUESTION 2 OF 3'),
      );
      await tester.pumpAndSettle();
      handle.dispose();
    });
  });

  group('AppPop, AppShake, AppShine, AppLiquidFill', () {
    testWidgets('settle cleanly and leave zero tickers after dispose', (
      tester,
    ) async {
      Widget build(int trigger, double progress) => MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AppPop(trigger: trigger, child: const Text('Pop')),
              AppShake(trigger: trigger, child: const Text('Shake')),
              const AppShine(child: Text('Shine')),
              SizedBox(
                width: 200,
                child: AppLiquidFill(
                  progress: progress,
                  fillColor: Colors.blue,
                  trackColor: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );

      await tester.pumpWidget(build(0, 0.33));
      await tester.pumpWidget(build(1, 0.66));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
