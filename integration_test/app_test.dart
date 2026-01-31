import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/main.dart';
import 'package:loan_management_system/providers/data_providers.dart';
import '../test/helpers/mock_repositories.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    // Simulate unauthenticated state for Login Screen test
    when(() => mockAuthRepository.authStateChanges).thenAnswer(
      (_) => Stream.value(AuthState(AuthChangeEvent.initialSession, null)),
    );
  });

  group('End-to-End Smoke Test', () {
    testWidgets('verify app launch shows Login screen', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(mockAuthRepository),
          ],
          child: const LoanManagementApp(),
        ),
      );

      await tester.pumpAndSettle();

      // Verify we are on the Login Screen
      expect(find.text('Login'), findsWidgets);
      expect(find.text('Welcome Back'), findsOneWidget);
    });
  });
}
