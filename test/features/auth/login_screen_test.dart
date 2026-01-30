import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/features/auth/presentation/screens/login_screen.dart';
import 'package:loan_management_system/features/auth/services/auth_service.dart';
import 'package:loan_management_system/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:loan_management_system/features/auth/presentation/widgets/auth_button.dart';

// Mock AuthService
class MockAuthService extends AuthService {
  @override
  Future<void> signIn({required String email, required String password}) async {
    // Mock success
    return;
  }
}

void main() {
  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(
          authService: null,
        ), // Will use default AuthService, but we are just rendering
      ),
    );

    // We expect it NOT to crash because we refactored AuthService to lazy load Supabase client
    // But LoginScreen creates AuthService() in initState.

    // Let's pass a MockAuthService just to be safe and clean
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authService: MockAuthService())),
    );

    // Verify Title
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign in to access your account'), findsOneWidget);

    // Verify Form Fields
    expect(find.widgetWithText(AuthTextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(AuthTextField, 'Password'), findsOneWidget);

    // Verify Buttons
    expect(find.widgetWithText(AuthButton, 'Sign In'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
  });

  testWidgets('LoginScreen validation works', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authService: MockAuthService())),
    );

    // Tap Sign In without entering data
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    // Verify error messages
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
