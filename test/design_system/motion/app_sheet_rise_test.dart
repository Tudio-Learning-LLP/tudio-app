import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/motion/motion.dart';

void main() {
  tearDown(() {
    AppMotion.subjectTransition = SubjectTransitionMode.sheetRise;
    AppSheetBackdropController.instance.reset();
  });

  GoRouter buildRouter({
    required ValueChanged<int> onHomeBuild,
    required ValueChanged<int> onDestBuild,
    ScrollController? scrollController,
  }) {
    var homeCount = 0;
    var destCount = 0;

    final cachedHome = Builder(
      builder: (context) {
        homeCount++;
        onHomeBuild(homeCount);
        return SheetRiseBackdrop(
          child: Scaffold(
            body: Center(
              child: ElevatedButton(
                key: const ValueKey('sheet-source'),
                onPressed: () => context.push('/subjects/physics'),
                child: const Text('Physics'),
              ),
            ),
          ),
        );
      },
    );

    return GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => cachedHome),
        GoRoute(
          path: '/subjects/:subjectId',
          pageBuilder: (context, state) => appSheetRisePage(
            context: context,
            key: state.pageKey,
            sourceId: state.pathParameters['subjectId']!,
            child: Builder(
              builder: (ctx) {
                destCount++;
                onDestBuild(destCount);
                return Scaffold(
                  body: ListView(
                    key: const ValueKey('sheet-scroll'),
                    controller: scrollController,
                    children: [
                      SizedBox(
                        key: const ValueKey('sheet-dest'),
                        height: 240,
                        child: ColoredBox(
                          color: Colors.blue,
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: IconButton(
                              key: const ValueKey('sheet-back'),
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () => ctx.pop(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 1600),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  testWidgets(
    'opens in ~420ms, builds destination and Home once, keeps size identical',
    (tester) async {
      var homeBuilds = 0;
      var destBuilds = 0;
      final router = buildRouter(
        onHomeBuild: (c) => homeBuilds = c,
        onDestBuild: (c) => destBuilds = c,
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(homeBuilds, 1);

      await tester.tap(find.text('Physics'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(tester.binding.transientCallbackCount, greaterThan(0));
      final t0Size = tester.getSize(find.byKey(const ValueKey('sheet-dest')));
      final t0Top = tester
          .getTopLeft(find.byKey(const ValueKey('sheet-dest')))
          .dy;

      await tester.pump(const Duration(milliseconds: 194));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      final tHalfSize = tester.getSize(
        find.byKey(const ValueKey('sheet-dest')),
      );
      final tHalfTop = tester
          .getTopLeft(find.byKey(const ValueKey('sheet-dest')))
          .dy;
      expect(tHalfSize, t0Size);
      expect(tHalfTop, lessThan(t0Top));

      // No expensive raster layers anywhere in the active transition tree.
      expect(find.byType(Opacity), findsNothing);
      expect(find.byType(ClipPath), findsNothing);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(ShaderMask), findsNothing);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      final t1Size = tester.getSize(find.byKey(const ValueKey('sheet-dest')));
      expect(t1Size, t0Size);
      expect(destBuilds, 1);
      expect(homeBuilds, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'drag dismiss: springs back below threshold, closes above, respects scroll',
    (tester) async {
      final scrollController = ScrollController();
      addTearDown(scrollController.dispose);
      final router = buildRouter(
        onHomeBuild: (_) {},
        onDestBuild: (_) {},
        scrollController: scrollController,
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Physics'));
      await tester.pumpAndSettle();

      // Below 22% threshold (height 600 -> 22% = 132px): springs back open.
      await tester.drag(
        find.byKey(const ValueKey('sheet-dest')),
        const Offset(0, 70),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sheet-dest')), findsOneWidget);

      // When scrolled past 0, dragging down scrolls list instead of closing.
      scrollController.jumpTo(300);
      await tester.pump();
      await tester.drag(
        find.byKey(const ValueKey('sheet-scroll')),
        const Offset(0, 200),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sheet-dest')), findsOneWidget);

      // Scroll back to 0 and drag past 22% threshold -> closes once.
      scrollController.jumpTo(0);
      await tester.pump();
      await tester.drag(
        find.byKey(const ValueKey('sheet-dest')),
        const Offset(0, 260),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sheet-source')), findsOneWidget);
      expect(find.byKey(const ValueKey('sheet-dest')), findsNothing);
    },
  );

  testWidgets('fast downward fling velocity commits dismiss close', (
    tester,
  ) async {
    final router = buildRouter(onHomeBuild: (_) {}, onDestBuild: (_) {});
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Physics'));
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(const ValueKey('sheet-dest')),
      const Offset(0, 60),
      1400,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sheet-source')), findsOneWidget);
  });

  testWidgets(
    'interrupt mid-open reverses smoothly without jump; back closes cleanly',
    (tester) async {
      final router = buildRouter(onHomeBuild: (_) {}, onDestBuild: (_) {});
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Physics'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final beforePopTop = tester
          .getTopLeft(find.byKey(const ValueKey('sheet-dest')))
          .dy;

      router.pop();
      await tester.pump(const Duration(milliseconds: 16));
      final afterPopTop = tester
          .getTopLeft(find.byKey(const ValueKey('sheet-dest')))
          .dy;

      // No sudden jump when reversing from the exact same eased curve value.
      expect((afterPopTop - beforePopTop).abs(), lessThan(40));

      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sheet-source')), findsOneWidget);

      // Re-open and close via in-page back button.
      await tester.tap(find.text('Physics'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('sheet-back')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('sheet-source')), findsOneWidget);
    },
  );

  testWidgets('reduced motion plays 120ms fade only with no grab handle', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    final router = buildRouter(onHomeBuild: (_) {}, onDestBuild: (_) {});
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Physics'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(find.byKey(const ValueKey('sheet-rise-grab-handle')), findsNothing);
    expect(find.byType(FadeTransition), findsWidgets);

    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('sheet-dest')), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
  });
}
