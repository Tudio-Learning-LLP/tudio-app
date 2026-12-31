import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/motion/motion.dart';

void main() {
  tearDown(() {
    AppMotion.subjectTransition = SubjectTransitionMode.sheetRise;
    AppMotion.sheetQuality = SheetQuality.high;
    AppSheetBackdropController.instance.reset();
    AppSheetBackdropController.instance.setQuality(SheetQuality.high);
    SheetRiseWarmupCache.instance.clear();
  });

  testWidgets(
    'route pushes and controller starts same frame; warm-up avoids rebuild',
    (tester) async {
      var homeBuilds = 0;
      var destBuilds = 0;
      var afterFirstFrameCalls = 0;

      Widget buildDest() => Builder(
        builder: (_) {
          destBuilds++;
          return const Scaffold(
            body: Column(
              children: [
                SizedBox(
                  key: ValueKey('shell-header'),
                  height: 56,
                  width: double.infinity,
                  child: Text('Header'),
                ),
                SheetRiseStaggerItem(
                  index: 0,
                  child: SizedBox(
                    key: ValueKey('chapter-row-0'),
                    height: 60,
                    width: double.infinity,
                    child: Text('Chapter 1'),
                  ),
                ),
              ],
            ),
          );
        },
      );

      final home = Builder(
        builder: (context) {
          homeBuilds++;
          return SheetRiseBackdrop(
            child: Scaffold(
              body: Center(
                child: Listener(
                  onPointerDown: (_) => warmUpSubjectSheet(
                    context,
                    cacheKey: 'physics:0',
                    slug: 'physics',
                    builder: buildDest,
                  ),
                  child: ElevatedButton(
                    key: const ValueKey('perf-source'),
                    onPressed: () => context.push('/subjects/physics'),
                    child: const Text('Physics'),
                  ),
                ),
              ),
            ),
          );
        },
      );

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(path: '/', builder: (_, _) => home),
          GoRoute(
            path: '/subjects/:subjectId',
            pageBuilder: (context, state) {
              final slug = state.pathParameters['subjectId']!;
              final warmed = SheetRiseWarmupCache.instance.take('$slug:0');
              return appSheetRisePage(
                context: context,
                key: state.pageKey,
                sourceId: slug,
                onAfterFirstFrame: () => afterFirstFrameCalls++,
                child: warmed ?? buildDest(),
              );
            },
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(homeBuilds, 1);

      // Pointer-down warms cache and pre-builds destination subtree once.
      final gesture = await tester.startGesture(
        tester.getCenter(find.byKey(const ValueKey('perf-source'))),
      );
      await tester.pump();
      expect(SheetRiseWarmupCache.instance.contains('physics:0'), isTrue);

      // Release triggers tap -> synchronous push + controller start.
      await gesture.up();
      await tester.pump();
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      expect(SheetRiseWarmupCache.instance.contains('physics:0'), isFalse);

      await tester.pump(const Duration(milliseconds: 16));
      expect(afterFirstFrameCalls, 1);

      // Shell header visible immediately with zero loading widget.
      expect(find.byKey(const ValueKey('shell-header')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      final earlySize = tester.getSize(
        find.byKey(const ValueKey('shell-header')),
      );

      // Chapter row opacity starts at 0 before t = 0.60 and rises after.
      final chapterFadeEarly = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byKey(const ValueKey('chapter-row-0')),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(chapterFadeEarly.opacity.value, lessThan(1.0));

      // Frame-by-frame continuity sampling: no sudden jump in Y position.
      var prevTop = tester
          .getTopLeft(find.byKey(const ValueKey('shell-header')))
          .dy;
      for (var i = 0; i < 18; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final top = tester
            .getTopLeft(find.byKey(const ValueKey('shell-header')))
            .dy;
        expect((top - prevTop).abs(), lessThan(220));
        prevTop = top;
      }

      await tester.pumpAndSettle();
      final endSize = tester.getSize(
        find.byKey(const ValueKey('shell-header')),
      );
      expect(endSize, earlySize);
      expect(destBuilds, 1);
      expect(homeBuilds, 1);
    },
  );

  testWidgets('balanced quality removes backdrop dim overlay', (tester) async {
    AppSheetBackdropController.instance.setQuality(SheetQuality.balanced);

    await tester.pumpWidget(
      const MaterialApp(
        home: SheetRiseBackdrop(child: Scaffold(body: Text('Home'))),
      ),
    );
    await tester.pump();
    expect(find.byType(ColoredBox), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(SheetRiseBackdrop),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
  });

  testWidgets('warm-up cache evicts unused entry after 5 seconds', (
    tester,
  ) async {
    SheetRiseWarmupCache.instance.warmUp(
      key: 'chemistry:0',
      builder: () => const SizedBox(),
    );
    expect(SheetRiseWarmupCache.instance.contains('chemistry:0'), isTrue);

    await tester.pump(const Duration(seconds: 6));
    expect(SheetRiseWarmupCache.instance.contains('chemistry:0'), isFalse);
  });
}
