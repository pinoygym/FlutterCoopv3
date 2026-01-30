import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:loan_management_system/features/auth/presentation/screens/register_screen.dart';
import 'package:loan_management_system/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:loan_management_system/features/auth/presentation/widgets/auth_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Mock SharedPreferences for testing
    SharedPreferences.setMockInitialValues({});

    // Initialize Supabase with mock credentials for testing
    await Supabase.initialize(
      url: 'https://test.supabase.co',
      anonKey: 'test-anon-key',
    );
  });
  testWidgets('RegisterScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    // Verify Title
    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Sign up to get started'), findsOneWidget);

    // Verify Fields
    expect(find.widgetWithText(AuthTextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(AuthTextField, 'Password'), findsOneWidget);
    expect(
      find.widgetWithText(AuthTextField, 'Confirm Password'),
      findsOneWidget,
    );

    // Verify Buttons
    expect(find.widgetWithText(AuthButton, 'Sign Up'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('RegisterScreen validation works', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

    // Tap sign up empty
    await tester.tap(find.text('Sign Up'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
