import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tudio_app/features/authentication/presentation/screens/phone_login_screen.dart';

void main() {
  testWidgets('phone field accepts digits only and limits input to 10 digits', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: PhoneLoginScreen())),
    );
    await tester.pump();

    final field = find.descendant(
      of: find.byKey(const ValueKey('v2-login-phone-field')),
      matching: find.byType(TextField),
    );
    expect(field, findsOneWidget);

    await tester.enterText(field, '98470123456789');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '9847012345');

    await tester.enterText(field, '98ab47-01 23+45');
    await tester.pump();
    expect(tester.widget<TextField>(field).controller!.text, '9847012345');
  });
}
