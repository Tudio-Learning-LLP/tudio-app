import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/app/app.dart';
import 'package:tudio_app/features/authentication/presentation/screens/splash_screen.dart';

void main() {
  testWidgets(
    'TudioApp boots to SplashScreen and advances to PhoneLoginScreen',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      await tester.pumpWidget(const ProviderScope(child: TudioApp()));
      await tester.pump();
      await tester.pump();

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.bySemanticsLabel('Tudio'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('v2-login-screen')), findsOneWidget);
    },
  );
}
