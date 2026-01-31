import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:loan_management_system/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:loan_management_system/features/auth/presentation/widgets/auth_button.dart';
import '../../helpers/test_fixtures.dart';

void main() {
  setUpAll(() async {
    await initSupabase();
  });
  testWidgets('ForgotPasswordScreen renders correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordScreen()));

    // Verify Title
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(
      find.text('Enter your email to receive a reset link'),
      findsOneWidget,
    );

    // Verify Fields
    expect(find.widgetWithText(AuthTextField, 'Email'), findsOneWidget);

    // Verify Buttons
    expect(find.widgetWithText(AuthButton, 'Send Reset Link'), findsOneWidget);
  });

  testWidgets('ForgotPasswordScreen validation works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordScreen()));

    // Tap button empty
    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
  });
}
