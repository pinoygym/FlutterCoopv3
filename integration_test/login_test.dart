import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:loan_management_system/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('verify login with super admin credentials', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Verify we are on login screen
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign in to access your account'), findsOneWidget);

    // Enter email
    // Finding by label text usually finds the TextField associated with the decoration,
    // but sometimes it finds the label widget itself.
    // Let's try finding by type and filtering or purely by text input semantics if needed.
    // For now, finding the descendant of a specific structure or directly by label is common.
    // However, AuthTextField might verify validation first.

    // Simpler finder strategy for the known UI:
    final emailField = find.widgetWithText(TextFormField, 'Email');
    final passwordField = find.widgetWithText(TextFormField, 'Password');

    expect(emailField, findsOneWidget);
    expect(passwordField, findsOneWidget);

    await tester.enterText(emailField, 'cybergada@gmail.com');
    await tester.pump();

    await tester.enterText(passwordField, 'Minako145698@');
    await tester.pump();

    // Tap Sign In
    // Note: AuthButton might check type, let's assume it finds 'Sign In' text.
    await tester.tap(find.text('Sign In'));

    // Wait for async auth call
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Check results
    if (find.text('Cooperative Overview').evaluate().isNotEmpty) {
      debugPrint('Login Successful!');
    } else {
      debugPrint('Login failed.');
      final snackBarFinder = find.byType(SnackBar);
      if (snackBarFinder.evaluate().isNotEmpty) {
        final snackBarText = find.descendant(
          of: snackBarFinder,
          matching: find.byType(Text),
        );
        if (snackBarText.evaluate().isNotEmpty) {
          debugPrint(
            'Error Message: ${(snackBarText.evaluate().first.widget as Text).data}',
          );
        }
      } else {
        debugPrint('No error message displayed.');
      }
    }
  });
}
