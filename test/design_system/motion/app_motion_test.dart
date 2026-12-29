import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/motion/motion.dart';

void main() {
  group('AppMotion tokens', () {
    test('defines expected durations, curves, stagger, and amplitudes', () {
      expect(AppMotion.instant, const Duration(milliseconds: 90));
      expect(AppMotion.fast, const Duration(milliseconds: 160));
      expect(AppMotion.base, const Duration(milliseconds: 280));
      expect(AppMotion.slow, const Duration(milliseconds: 480));
      expect(AppMotion.hero, const Duration(milliseconds: 700));
      expect(AppMotion.staggerStep, const Duration(milliseconds: 45));
      expect(AppMotion.maxTotalStagger, const Duration(milliseconds: 400));
      expect(AppMotion.pressScale, 0.97);
      expect(AppMotion.riseOffset, 12.0);
      expect(AppMotion.staggerDelayFor(0), Duration.zero);
      expect(AppMotion.staggerDelayFor(20), const Duration(milliseconds: 400));
    });
  });

  group('AppReveal', () {
    testWidgets('plays once across rebuilds and settles at full opacity', (
      tester,
    ) async {
      final cache = <Object>{};
      Widget build(int count) => MaterialApp(
        home: Scaffold(
          body: AppReveal(
            cacheKey: 'item-0',
            playOnceCache: cache,
            child: Text('Count $count'),
          ),
        ),
      );

      await tester.pumpWidget(build(1));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('Count 1'), findsOneWidget);

      await tester.pumpWidget(build(2));
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.text('Count 2'), findsOneWidget);
    });

    testWidgets('renders final state instantly under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: AppReveal(index: 2, child: Text('Instant'))),
          ),
        ),
      );
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(find.text('Instant'), findsOneWidget);
    });
  });

  group('AppCountUp', () {
    testWidgets(
      'final text matches formatted string and Semantics exposes final',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: AppCountUp(value: 54, format: (v) => '$v%')),
          ),
        );

        expect(
          tester.getSemantics(find.byType(AppCountUp)),
          isSemantics(label: '54%'),
        );

        await tester.pumpAndSettle();
        expect(find.text('54%'), findsWidgets);
        handle.dispose();
      },
    );
  });

  group('AppProgressFill', () {
    testWidgets('matches static rect width at settled progress', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 200,
              height: 10,
              child: AppProgressFill(
                progress: 0.5,
                child: ColoredBox(
                  key: ValueKey('progress-fill'),
                  color: Colors.blue,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.byKey(const ValueKey('progress-fill')));
      expect(rect.width, closeTo(100.0, 0.5));
      expect(rect.height, closeTo(10.0, 0.5));
    });
  });

  group('AppPressable', () {
    testWidgets('fires child onTap exactly once and preserves hit area', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AppPressable(
                enableHaptics: false,
                child: SizedBox(
                  width: 120,
                  height: 48,
                  child: GestureDetector(
                    onTap: () => taps++,
                    child: const Text('Tap me'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final beforeRect = tester.getRect(find.byType(AppPressable));
      await tester.tap(find.text('Tap me'));
      await tester.pumpAndSettle();

      expect(taps, 1);
      final afterRect = tester.getRect(find.byType(AppPressable));
      expect(afterRect, beforeRect);
    });
  });

  group('AppDockMotion', () {
    testWidgets('bounces on false -> true and disposes cleanly', (
      tester,
    ) async {
      Widget build(bool selected) => MaterialApp(
        home: Scaffold(
          body: AppDockMotion(
            selected: selected,
            child: const Icon(Icons.home_outlined),
          ),
        ),
      );

      await tester.pumpWidget(build(false));
      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  });
}
