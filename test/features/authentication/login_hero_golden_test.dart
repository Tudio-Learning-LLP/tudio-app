import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/features/authentication/presentation/widgets/login_hero.dart';

void main() {
  Widget buildHero({double? freezeAtSeconds, bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(
        size: const Size(390, 844),
        disableAnimations: disableAnimations,
      ),
      child: MaterialApp(
        home: Scaffold(
          backgroundColor: const Color(0xFFFFFDF4),
          body: Center(
            child: SizedBox(
              width: 338,
              height: 270,
              child: RepaintBoundary(
                child: LoginHero(height: 270, freezeAtSeconds: freezeAtSeconds),
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final sample in const [
    (name: 'rest', freezeAt: null, disable: true),
    (name: 't1s', freezeAt: 1.0, disable: false),
    (name: 't3s', freezeAt: 3.0, disable: false),
    (name: 't4s', freezeAt: 4.0, disable: false),
  ]) {
    testWidgets('LoginHero golden (${sample.name})', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        buildHero(
          freezeAtSeconds: sample.freezeAt,
          disableAnimations: sample.disable,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      await expectLater(
        find.byType(LoginHero),
        matchesGoldenFile('goldens/login_hero_${sample.name}.png'),
      );
    });
  }
}
