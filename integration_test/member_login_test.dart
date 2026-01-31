import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:loan_management_system/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('verify login with member credentials', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Use known user (temporarily set to MEMBER role)
    final testEmail = 'cybergada@gmail.com';
    final testPassword = 'Minako145698@';
    final testName = 'Cybergada';

    // 2. Perform Login via UI
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      testEmail,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      testPassword,
    );
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // 3. Verify Redirection to Member Dashboard
    if (find.text('My Portal').evaluate().isNotEmpty) {
      debugPrint('Member Login Successful!');

      // 4. Verify Member Data
      expect(find.text(testName), findsOneWidget); // Name
      expect(find.text('MEMBER'), findsOneWidget); // Role

      debugPrint('Member data verified.');
    } else {
      debugPrint('Member Login failed or redirection incorrect.');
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
      }

      fail('Did not redirect to Member Dashboard');
    }
  });
}
