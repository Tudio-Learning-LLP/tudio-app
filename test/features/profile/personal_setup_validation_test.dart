import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/app/router/route_names.dart';
import 'package:tudio_app/features/profile/presentation/screens/personal_setup_screen.dart';

void main() {
  testWidgets(
    'PersonalSetupScreen blocks Continue until name, gender, and district are filled',
    (tester) async {
      final router = GoRouter(
        initialLocation: RoutePaths.onboardingGender,
        routes: [
          GoRoute(
            path: RoutePaths.onboardingGender,
            builder: (_, _) => const PersonalSetupScreen(),
          ),
          GoRoute(
            path: RoutePaths.onboardingSyllabus,
            builder: (_, _) =>
                const Scaffold(body: Center(child: Text('Academic Setup'))),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );
      await tester.pumpAndSettle();

      // Empty form: Continue must stay on Personal Setup and show errors.
      await tester.tap(find.byKey(const ValueKey('v2-setup-continue')));
      await tester.pump();
      expect(find.byType(PersonalSetupScreen), findsOneWidget);
      expect(find.text('Academic Setup'), findsNothing);
      expect(find.text('Please enter your full name.'), findsOneWidget);
      expect(find.text('Please select your gender.'), findsOneWidget);
      expect(find.text('Please select your district.'), findsOneWidget);

      // Fill name only: still blocked until gender and district are chosen.
      await tester.enterText(
        find.byKey(const ValueKey('v2-setup-name-field')),
        'Asha',
      );
      await tester.tap(find.byKey(const ValueKey('v2-setup-continue')));
      await tester.pump();
      expect(find.text('Academic Setup'), findsNothing);
      expect(find.text('Please enter your full name.'), findsNothing);
      expect(find.text('Please select your gender.'), findsOneWidget);
      expect(find.text('Please select your district.'), findsOneWidget);

      // Select gender and district: Continue advances cleanly.
      await tester.tap(find.text('Female'));
      await tester.pump();
      await tester.ensureVisible(find.text('Select your district'));
      await tester.tap(find.text('Select your district'));
      await tester.pumpAndSettle();
      final sheetScrollable = find.descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.text('Ernakulam'),
        120,
        scrollable: sheetScrollable,
      );
      await tester.tap(find.text('Ernakulam'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('v2-setup-continue')));
      await tester.pumpAndSettle();
      expect(find.text('Academic Setup'), findsOneWidget);
    },
  );
}
