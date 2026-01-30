import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/features/auth/presentation/screens/login_screen.dart';
import 'package:loan_management_system/providers/data_providers.dart';
import '../helpers/mock_repositories.dart';

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  testWidgets('LoginScreen shows error on invalid credentials', (
    WidgetTester tester,
  ) async {
    // Arrange
    when(
      () => mockAuthRepository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow('Invalid credentials');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockAuthRepository),
        ],
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

    // Act
    await tester.enterText(find.byType(TextField).at(0), 'test@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'wrongpassword');
    final signInButtonFinder = find.text('Sign In');
    await tester.ensureVisible(signInButtonFinder);
    await tester.tap(signInButtonFinder);
    await tester.pumpAndSettle();

    // Assert
    expect(find.textContaining('Invalid credentials'), findsOneWidget);
  });
}
