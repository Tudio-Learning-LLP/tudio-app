import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/features/authentication/presentation/widgets/login_hero.dart';

class _BuildCountingParent extends StatelessWidget {
  const _BuildCountingParent({required this.onBuild});

  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return const Scaffold(
      body: Center(
        child: SizedBox(
          width: 338,
          child: LoginHero(key: ValueKey('v2-login-illustration'), height: 270),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('wraps three layers in separate RepaintBoundaries', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 338, child: LoginHero(height: 270)),
        ),
      ),
    );

    final back = tester.renderObject(
      find.byKey(const ValueKey('login-hero-back-boundary')),
    );
    final dynamicLayer = tester.renderObject(
      find.byKey(const ValueKey('login-hero-dynamic-boundary')),
    );
    final front = tester.renderObject(
      find.byKey(const ValueKey('login-hero-front-boundary')),
    );

    expect(back, isA<RenderRepaintBoundary>());
    expect(dynamicLayer, isA<RenderRepaintBoundary>());
    expect(front, isA<RenderRepaintBoundary>());
    expect(back.isRepaintBoundary, isTrue);
    expect(dynamicLayer.isRepaintBoundary, isTrue);
    expect(front.isRepaintBoundary, isTrue);
  });

  testWidgets('pumping 120 frames does not rebuild parent widget', (
    tester,
  ) async {
    var parentBuilds = 0;
    await tester.pumpWidget(
      MaterialApp(home: _BuildCountingParent(onBuild: () => parentBuilds++)),
    );
    expect(parentBuilds, 1);

    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(parentBuilds, 1);
  });

  testWidgets('disableAnimations: true does not schedule animation frames', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(width: 338, child: LoginHero(height: 270)),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('TickerMode(enabled: false) pauses frame scheduling', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TickerMode(
        enabled: false,
        child: MaterialApp(
          home: Scaffold(
            body: SizedBox(width: 338, child: LoginHero(height: 270)),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('keyboard open pauses and close resumes cleanly without leaks', (
    tester,
  ) async {
    Widget buildWithInset(double bottom) {
      return MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(viewInsets: EdgeInsets.only(bottom: bottom)),
          child: const Scaffold(
            resizeToAvoidBottomInset: false,
            body: SizedBox(width: 338, child: LoginHero(height: 270)),
          ),
        ),
      );
    }

    await tester.pumpWidget(buildWithInset(0));
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.transientCallbackCount, 1);

    await tester.pumpWidget(buildWithInset(280));
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);

    await tester.pumpWidget(buildWithInset(0));
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.transientCallbackCount, 1);

    // Dispose cleanly with no active ticker assertion.
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });
}
