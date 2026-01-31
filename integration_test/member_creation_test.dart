import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:loan_management_system/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('verify member creation flow', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    // Login logic
    final emailField = find.widgetWithText(TextFormField, 'Email');
    final passwordField = find.widgetWithText(TextFormField, 'Password');

    if (emailField.evaluate().isNotEmpty) {
      await tester.enterText(emailField, 'cybergada@gmail.com');
      await tester.pump();
      await tester.enterText(passwordField, 'Minako145698@');
      await tester.pump();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }

    // Verify Dashboard
    expect(find.text('Cooperative Overview'), findsOneWidget);

    // Navigate to Add Member Screen
    debugPrint('Navigating to Add Member Screen');
    final registerButton = find.text('Register New Member');

    // Attempt to ensure visible
    await tester.dragUntilVisible(
      registerButton,
      find.byType(SingleChildScrollView).first,
      const Offset(0, -50),
    );
    await tester.pumpAndSettle();

    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Verify we are on Add Member Screen
    debugPrint('Verifying Add Member Screen');
    expect(find.text('Add New Member'), findsOneWidget);

    // Generate unique email to avoid unique constraint if backend enforces it
    final uniqueEmail =
        'testmember_${DateTime.now().millisecondsSinceEpoch}@example.com';

    // Fill form
    debugPrint('Filling form');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Integration Test Member',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      uniqueEmail,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '09123456789',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      'Test Address',
    );

    // Tap Save Member
    debugPrint('Saving member');
    final saveButton = find.text('Save Member');
    // Save button might be at the bottom
    // We try to find scrollable in this route.
    await tester.dragUntilVisible(
      saveButton,
      find.byType(SingleChildScrollView).last,
      const Offset(0, -50),
    );
    await tester.tap(saveButton);

    // Wait for Supabase to process
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Verify we returned to Dashboard (or wherever we came from)
    expect(find.text('Cooperative Overview'), findsOneWidget);

    // Optional: Verify Snack bar
    // expect(find.text('Member added successfully'), findsOneWidget);
  });
}
