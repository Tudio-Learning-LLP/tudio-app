import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/design_system/theme/app_theme.dart';
import 'package:tudio_app/features/home/presentation/screens/global_search_screen.dart';
import 'package:tudio_app/l10n/app_localizations.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.light,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: child,
    );
  }

  testWidgets('shows subjects and filters live by query', (tester) async {
    await tester.pumpWidget(wrap(const GlobalSearchScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('v2-search-screen')), findsOneWidget);
    expect(find.text('Physics'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('v2-search-input')),
      'periodic',
    );
    await tester.pumpAndSettle();

    expect(find.text('Matching chapters'), findsOneWidget);
    expect(find.byKey(const ValueKey('v2-search-empty')), findsNothing);
  });

  testWidgets('shows clean empty state when nothing matches', (tester) async {
    await tester.pumpWidget(
      wrap(const GlobalSearchScreen(initialQuery: 'zzzz-no-match')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('v2-search-empty')), findsOneWidget);
  });
}
