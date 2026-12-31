import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/motion/motion.dart';

void main() {
  tearDown(() {
    AppMotion.intensity = AppMotionIntensity.signature;
  });

  group('AppMotion intensity', () {
    test(
      'calm equals original baseline tokens; signature and bold scale up',
      () {
        AppMotion.intensity = AppMotionIntensity.calm;
        expect(AppMotion.activeRiseOffset, AppMotion.riseOffset);
        expect(AppMotion.activePressScale, AppMotion.pressScale);
        expect(AppMotion.activeStaggerStep, AppMotion.staggerStep);
        expect(AppMotion.activeMaxTotalStagger, AppMotion.maxTotalStagger);

        AppMotion.intensity = AppMotionIntensity.signature;
        expect(AppMotion.activeRiseOffset, 28.0);
        expect(AppMotion.activeEntryScale, 0.94);
        expect(AppMotion.activePressScale, 0.94);
        expect(AppMotion.activeStaggerStep, const Duration(milliseconds: 70));
        expect(
          AppMotion.activeMaxTotalStagger,
          const Duration(milliseconds: 560),
        );
        expect(AppMotion.activeRouteSlidePx, 36.0);
        expect(AppMotion.activeRouteScaleBegin, 0.92);

        AppMotion.intensity = AppMotionIntensity.bold;
        expect(AppMotion.activeRiseOffset, greaterThan(28.0));
        expect(AppMotion.activePressScale, lessThan(0.94));
      },
    );
  });

  group('AppStaggerWords', () {
    testWidgets('exposes only the full string to Semantics', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: AppStaggerWords(text: 'Study dashboard')),
        ),
      );
      expect(
        tester.getSemantics(find.byType(AppStaggerWords)),
        isSemantics(label: 'Study dashboard'),
      );
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('Malayalam locale falls back to fade without splitting words', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppStaggerWords(text: 'പഠന ഡാഷ്ബോർഡ്', isMalayalam: true),
          ),
        ),
      );
      expect(find.text('പഠന ഡാഷ്ബോർഡ്'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group('AppNumberFlip', () {
    testWidgets('exposes final formatted text only to Semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      Widget build(int v) => MaterialApp(
        home: Scaffold(
          body: AppNumberFlip(value: v, suffix: '%'),
        ),
      );
      await tester.pumpWidget(build(54));
      await tester.pumpWidget(build(90));
      expect(
        tester.getSemantics(find.byType(AppNumberFlip)),
        isSemantics(label: '90%'),
      );
      await tester.pumpAndSettle();
      handle.dispose();
    });
  });

  group('AppSwipeableSelection', () {
    for (final slotCount in const [2, 3, 5]) {
      testWidgets(
        'snaps to target slot on horizontal drag ($slotCount slots)',
        (tester) async {
          int selected = 0;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 300,
                    height: 48,
                    child: StatefulBuilder(
                      builder: (context, setState) => AppSwipeableSelection(
                        slotCount: slotCount,
                        selectedIndex: selected,
                        enableHaptics: false,
                        onSelected: (next) => setState(() => selected = next),
                        child: const ColoredBox(color: Colors.transparent),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.drag(
            find.byType(AppSwipeableSelection),
            const Offset(260, 0),
          );
          await tester.pumpAndSettle();
          expect(selected, slotCount - 1);
        },
      );
    }
  });

  group('AppParallax, AppTilt, AppMagnetic, AppRipplePulse', () {
    testWidgets('render cleanly and dispose with zero active tickers', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                AppParallax(scrollOffset: 40, child: Text('Parallax')),
                AppTilt(child: Text('Tilt')),
                AppMagnetic(child: Text('Magnetic')),
                AppRipplePulse(child: Text('Pulse')),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('Pulse'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  });
}
