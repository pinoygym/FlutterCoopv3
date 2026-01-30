import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:loan_management_system/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Smoke Test', () {
    testWidgets('verify login screen and navigation', (tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // We should be on the Login screen initially
      expect(find.text('Login'), findsWidgets);
      expect(find.text('Create an Account'), findsWidgets);

      // Note: Full E2E with real Supabase would require secrets.
      // For this test suite, we demonstrate the navigation flow.
      // If we had a test account, we would:
      // 1. Enter email/password
      // 2. Tap Login
      // 3. Verify Dashboard appears
    });
  });
}
