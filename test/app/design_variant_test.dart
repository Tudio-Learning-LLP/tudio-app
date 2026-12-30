import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/app/app.dart';
import 'package:tudio_app/app/router/app_router.dart';
import 'package:tudio_app/app/router/route_guards.dart';
import 'package:tudio_app/app/router/route_names.dart';
import 'package:tudio_app/ui/theme/tudio_theme.dart';

class _SignedInGuardNotifier extends RouteGuardNotifier {
  @override
  RouteGuardState build() => const RouteGuardState(
    authStatus: AuthSessionStatus.authenticated,
    onboardingStatus: OnboardingStatus.completed,
    entitlementStatus: EntitlementStatus.granted,
  );
}

void main() {
  testWidgets('TudioApp uses TudioTheme.light and 3-tab AppShell', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
    );

    final container = ProviderContainer(
      overrides: [
        routeGuardStateProvider.overrideWith(_SignedInGuardNotifier.new),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const TudioApp()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('v2-login-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('v2-login-illustration')), findsOneWidget);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(
      materialApp.theme?.colorScheme.primary,
      TudioTheme.light.colorScheme.primary,
    );

    container.read(appRouterProvider).go(RoutePaths.home);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('shell-v2')), findsOneWidget);
    expect(find.byKey(const ValueKey('v2-home-screen')), findsOneWidget);
    expect(find.byKey(const ValueKey('v2-home-illustration')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('shell-v2-tab-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('v2-subjects-screen')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('shell-v2-tab-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('v2-profile-screen')), findsOneWidget);
  });
}
