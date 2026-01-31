import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:loan_management_system/features/auth/services/auth_service.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockSession extends Mock implements Session {}

class MockUser extends Mock implements User {}

void main() {
  late MockSupabaseClient mockSupabaseClient;
  late MockGoTrueClient mockAuth;
  late AuthService authService;

  setUp(() {
    mockSupabaseClient = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    when(() => mockSupabaseClient.auth).thenReturn(mockAuth);
    authService = AuthService(supabase: mockSupabaseClient);
    registerFallbackValue('string');
  });

  group('AuthService', () {
    test('signIn calls supabase.auth.signInWithPassword', () async {
      when(
        () => mockAuth.signInWithPassword(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer(
        (_) async => AuthResponse(session: MockSession(), user: MockUser()),
      );

      await authService.signIn(email: 'test@example.com', password: 'password');

      verify(
        () => mockAuth.signInWithPassword(
          email: 'test@example.com',
          password: 'password',
        ),
      ).called(1);
    });

    test('signOut calls supabase.auth.signOut', () async {
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      await authService.signOut();

      verify(() => mockAuth.signOut()).called(1);
    });

    test('currentSession returns session from supabase.auth', () {
      final mockSession = MockSession();
      when(() => mockAuth.currentSession).thenReturn(mockSession);

      expect(authService.currentSession, mockSession);
    });
  });
}
