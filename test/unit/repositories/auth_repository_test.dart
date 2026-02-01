import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bpaco_coop_one/data/repositories/auth_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late AuthRepository repository;
  late MockSupabaseClient mockClient;
  late MockGoTrueClient mockGoTrueClient;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockGoTrueClient = MockGoTrueClient();
    when(() => mockClient.auth).thenReturn(mockGoTrueClient);
    repository = AuthRepository(client: mockClient);
  });

  group('AuthRepository', () {
    const email = 'test@example.com';
    const password = 'password123';

    test('signIn calls signInWithPassword on Supabase auth', () async {
      // Arrange
      when(
        () => mockGoTrueClient.signInWithPassword(
          email: email,
          password: password,
        ),
      ).thenAnswer((_) async => AuthResponse(session: null, user: null));

      // Act
      await repository.signIn(email: email, password: password);

      // Assert
      verify(
        () => mockGoTrueClient.signInWithPassword(
          email: email,
          password: password,
        ),
      ).called(1);
    });

    test('signUp calls signUp on Supabase auth', () async {
      // Arrange
      final data = {'name': 'Test User'};
      when(
        () => mockGoTrueClient.signUp(
          email: email,
          password: password,
          data: data,
        ),
      ).thenAnswer((_) async => AuthResponse(session: null, user: null));

      // Act
      await repository.signUp(email: email, password: password, data: data);

      // Assert
      verify(
        () => mockGoTrueClient.signUp(
          email: email,
          password: password,
          data: data,
        ),
      ).called(1);
    });

    test('signOut calls signOut on Supabase auth', () async {
      // Arrange
      when(() => mockGoTrueClient.signOut()).thenAnswer((_) async {});

      // Act
      await repository.signOut();

      // Assert
      verify(() => mockGoTrueClient.signOut()).called(1);
    });

    test('authStateChanges returns stream from Supabase auth', () {
      // Arrange
      final stream = Stream<AuthState>.fromIterable([
        AuthState(AuthChangeEvent.initialSession, null),
      ]);
      when(() => mockGoTrueClient.onAuthStateChange).thenAnswer((_) => stream);

      // Act
      final result = repository.authStateChanges;

      // Assert
      expect(result, emits(isA<AuthState>()));
      verify(() => mockGoTrueClient.onAuthStateChange).called(1);
    });

    test(
      'resetPassword calls resetPasswordForEmail on Supabase auth',
      () async {
        // Arrange
        when(
          () => mockGoTrueClient.resetPasswordForEmail(email),
        ).thenAnswer((_) async {});

        // Act
        await repository.resetPassword(email);

        // Assert
        verify(() => mockGoTrueClient.resetPasswordForEmail(email)).called(1);
      },
    );
  });
}
