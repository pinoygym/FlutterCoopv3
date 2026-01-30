import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_coop_v3/features/auth/presentation/screens/login_screen.dart';
import 'package:flutter_coop_v3/data/repositories/auth_repository.dart';
import 'package:flutter_coop_v3/providers/data_providers.dart';
import '../../helpers/test_fixtures.dart';
import 'package:flutter_coop_v3/features/auth/presentation/widgets/auth_text_field.dart';
import 'package:flutter_coop_v3/features/auth/presentation/widgets/auth_button.dart';
import 'package:mocktail/mocktail.dart';

// Mock AuthRepository
class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  testWidgets('LoginScreen renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepository),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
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
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepository),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    // Tap Sign In without entering data
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    // Verify error messages
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
  });
}
