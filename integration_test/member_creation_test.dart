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
      debugPrint('Logging in...');
      await tester.enterText(emailField, 'cybergada@gmail.com');
      await tester.pump();
      await tester.enterText(passwordField, 'Minako145698@');
      await tester.pump();
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle(const Duration(seconds: 5));
    }

    // Verify Dashboard
    debugPrint('Verifying Dashboard...');
    expect(find.text('Cooperative Overview'), findsOneWidget);

    // Navigate to Add Member Screen
    debugPrint('Navigating to Member Registry...');
    final registerButton = find.text('Register New Member');

    // Dashboard uses CustomScrollView
    await tester.dragUntilVisible(
      registerButton,
      find.byType(CustomScrollView),
      const Offset(0, -100),
    );
    await tester.pumpAndSettle();

    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    // Verify we are on Member List Screen
    debugPrint('Verifying Member List Screen...');
    expect(find.text('Members'), findsOneWidget);

    // Tap FAB to add member
    final fab = find.byType(FloatingActionButton);
    expect(fab, findsOneWidget);
    await tester.tap(fab);
    await tester.pumpAndSettle();

    // Verify we are on Add Member Screen
    debugPrint('Verifying Add Member Screen...');
    expect(find.text('Add Member'), findsOneWidget);

    // Generate unique email
    final uniqueEmail =
        'testmember_${DateTime.now().millisecondsSinceEpoch}@example.com';

    // Fill form
    debugPrint('Filling form...');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name *'),
      'Integration Test Member',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      uniqueEmail,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '09123456789',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Address'),
      'Test Address',
    );

    // Tap Save Member
    debugPrint('Saving member...');
    final saveButton = find.text('Save Member');
    // AddMemberScreen uses ListView
    await tester.dragUntilVisible(
      saveButton,
      find.byType(ListView),
      const Offset(0, -100),
    );
    await tester.pumpAndSettle();
    await tester.tap(saveButton);

    // Wait for Supabase to process
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // Verify success - should be back on Member List Screen
    expect(find.text('Members'), findsOneWidget);
  });
}
