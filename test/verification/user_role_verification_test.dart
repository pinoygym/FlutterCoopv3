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
import 'package:loan_management_system/data/repositories/auth_repository.dart';
import 'package:loan_management_system/data/repositories/dashboard_repository.dart';
import 'package:loan_management_system/data/repositories/member_dashboard_repository.dart';
import 'package:loan_management_system/data/repositories/inbox_repository.dart';
import 'package:loan_management_system/data/repositories/qr_scanner_repository.dart';
import 'package:loan_management_system/logic/version_check_service.dart';
import '../helpers/mock_definitions.dart';

// Create a concrete implementation of AuthRepository for testing
class MockAuthRepository extends Mock implements AuthRepository {
  final AuthState _authState;

  MockAuthRepository(this._authState);

  @override
  Stream<AuthState> get authStateChanges => Stream.value(_authState);
}

class MockAuthState extends AuthState {
  MockAuthState({Session? session})
    : super(AuthChangeEvent.initialSession, session);
}

class MockDashboardRepository extends Mock implements DashboardRepository {
  @override
  Future<Map<String, dynamic>> getDashboardStats() async => {};
}

class MockVersionCheckService extends Mock implements VersionCheckService {
  @override
  Future<VersionStatus> checkVersion() async => VersionStatus.upToDate;
}

class MockMemberDashboardRepository extends Mock
    implements MemberDashboardRepository {
  @override
  Future<List<Map<String, dynamic>>> getMemberLands() async => [];
  @override
  Future<List<Map<String, dynamic>>> getMemberTransactions({
    int page = 0,
    int limit = 20,
  }) async => [];
  @override
  Future<List<Map<String, dynamic>>> getMemberProjects() async => [];
  @override
  Future<List<Map<String, dynamic>>> getMemberLoans() async => [];
  @override
  Future<Map<String, dynamic>?> getCurrentMemberProfile() async => null;
}

class MockInboxRepository extends Mock implements InboxRepository {
  @override
  Stream<int> getUnreadCountStream() => Stream.value(0);
}

class MockQRScannerRepository extends Mock implements QRScannerRepository {}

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
        // Mock repositories and services used by screens
        dashboardRepositoryProvider.overrideWithValue(
          MockDashboardRepository(),
        ),
        versionCheckServiceProvider.overrideWithValue(
          MockVersionCheckService(),
        ),
        memberDashboardRepositoryProvider.overrideWithValue(
          MockMemberDashboardRepository(),
        ),
        inboxRepositoryProvider.overrideWithValue(MockInboxRepository()),
        qrScannerRepositoryProvider.overrideWithValue(
          MockQRScannerRepository(),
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
    await tester.pump(); // Build AuthGate
    await tester.pump(); // Build transition/loading
    await tester.pump(
      const Duration(milliseconds: 100),
    ); // Build MemberDashboardScreen

    expect(find.byType(MemberDashboardScreen), findsOneWidget);
  });
}
