import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:loan_management_system/features/auth/presentation/auth_gate.dart';
import 'package:loan_management_system/features/auth/presentation/screens/login_screen.dart';
import 'package:loan_management_system/features/dashboard/dashboard_screen.dart';
import 'package:loan_management_system/features/member_dashboard/screens/member_dashboard_screen.dart';
import 'package:loan_management_system/features/auth/presentation/screens/pending_verification_screen.dart';
import 'package:loan_management_system/providers/data_providers.dart';
import '../helpers/mock_definitions.dart';

// Create a concrete implementation of AuthRepository for testing
class MockAuthRepository extends Mock implements AuthRepository {
  final AuthState _authState;

  MockAuthRepository(this._authState);

  @override
  Stream<AuthState> get authStateChanges => Stream.value(_authState);
}

class MockAuthState extends AuthState {
  final Session? _session;
  final bool _isLoading;

  MockAuthState({Session? session, bool isLoading = false})
    : _session = session,
      _isLoading = isLoading,
      super(
        session: session,
        event: AuthChangeEvent.initialSession,
        isLoading: isLoading,
      );
}

void main() {
  late MockSupabaseClient mockClient;
  late MockGoTrueClient mockGoTrueClient;

  setUpAll(() {
    registerFallbackValue(AuthChangeEvent.initialSession);
  });

  setUp(() {
    mockClient = MockSupabaseClient();
    mockGoTrueClient = MockGoTrueClient();
    when(() => mockClient.auth).thenReturn(mockGoTrueClient);
    SharedPreferences.setMockInitialValues({});
  });

  Widget createSubject(AuthState authState, Map<String, dynamic>? userProfile) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(MockAuthRepository(authState)),
        userRoleProvider.overrideWith(
          (ref, userId) => Future.value(userProfile),
        ),
      ],
      child: const MaterialApp(home: AuthGate()),
    );
  }

  testWidgets('AuthGate shows LoginScreen when unauthenticated', (
    tester,
  ) async {
    final state = MockAuthState(session: null);

    await tester.pumpWidget(createSubject(state, null));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets(
    'AuthGate redirects to PendingVerificationScreen when status is PENDING',
    (tester) async {
      final user = User(
        id: 'user-123',
        appMetadata: {},
        userMetadata: {},
        aud: 'authenticated',
        createdAt: DateTime.now().toIso8601String(),
      );
      final session = Session(
        accessToken: 'token',
        tokenType: 'bearer',
        user: user,
      );

      final state = MockAuthState(session: session);
      final profile = {'role': 'MEMBER', 'status': 'PENDING'};

      await tester.pumpWidget(createSubject(state, profile));
      await tester.pumpAndSettle();

      expect(find.byType(PendingVerificationScreen), findsOneWidget);
    },
  );

  testWidgets('AuthGate redirects to DashboardScreen when ADMIN and ACTIVE', (
    tester,
  ) async {
    final user = User(
      id: 'admin-123',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
    );
    final session = Session(
      accessToken: 'token',
      tokenType: 'bearer',
      user: user,
    );

    final state = MockAuthState(session: session);
    final profile = {'role': 'ADMIN', 'status': 'ACTIVE'};

    await tester.pumpWidget(createSubject(state, profile));
    await tester.pumpAndSettle();

    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  testWidgets('AuthGate redirects to MemberDashboard when MEMBER and ACTIVE', (
    tester,
  ) async {
    final user = User(
      id: 'member-123',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
    );
    final session = Session(
      accessToken: 'token',
      tokenType: 'bearer',
      user: user,
    );

    final state = MockAuthState(session: session);
    final profile = {'role': 'MEMBER', 'status': 'ACTIVE'};

    await tester.pumpWidget(createSubject(state, profile));
    await tester.pumpAndSettle();

    expect(find.byType(MemberDashboardScreen), findsOneWidget);
  });
}
