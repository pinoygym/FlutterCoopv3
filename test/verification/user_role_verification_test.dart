import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bpaco_coop_one/features/auth/presentation/auth_gate.dart';
import 'package:bpaco_coop_one/features/auth/presentation/screens/login_screen.dart';
import 'package:bpaco_coop_one/features/dashboard/dashboard_screen.dart';
import 'package:bpaco_coop_one/features/member_dashboard/screens/member_dashboard_screen.dart';
import 'package:bpaco_coop_one/features/auth/presentation/screens/pending_verification_screen.dart';
import 'package:bpaco_coop_one/providers/data_providers.dart';
import 'package:bpaco_coop_one/data/repositories/auth_repository.dart';
import 'package:bpaco_coop_one/data/repositories/dashboard_repository.dart';
import 'package:bpaco_coop_one/data/repositories/member_dashboard_repository.dart';
import 'package:bpaco_coop_one/data/repositories/inbox_repository.dart';
import 'package:bpaco_coop_one/data/repositories/qr_scanner_repository.dart';
import 'package:bpaco_coop_one/logic/version_check_service.dart';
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

// --- Fakes for NetworkImage ---
class FakeHttpHeaders extends Fake implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  void removeAll(String name) {}
}

class MockHttpClientResponse extends Mock implements HttpClientResponse {}

class FakeHttpClientRequest extends Fake implements HttpClientRequest {
  final _headers = FakeHttpHeaders();
  final _response = MockHttpClientResponse();

  FakeHttpClientRequest() {
    when(() => _response.statusCode).thenReturn(200);
    when(() => _response.contentLength).thenReturn(transparentImage.length);
    when(() => _response.headers).thenReturn(_headers); // Re-use fake headers
    when(
      () => _response.compressionState,
    ).thenReturn(HttpClientResponseCompressionState.notCompressed);
    when(
      () => _response.listen(
        any(),
        onDone: any(named: 'onDone'),
        onError: any(named: 'onError'),
        cancelOnError: any(named: 'cancelOnError'),
      ),
    ).thenAnswer((invocation) {
      final onData =
          invocation.positionalArguments[0] as void Function(List<int>);
      final onDone = invocation.namedArguments[#onDone] as void Function()?;
      onData(transparentImage);
      onDone?.call();
      return MockStreamSubscription<List<int>>();
    });
  }

  @override
  HttpHeaders get headers => _headers;

  @override
  Future<HttpClientResponse> close() async => _response;

  @override
  bool persistentConnection = true;

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;
}

class FakeHttpClient extends Fake implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    return FakeHttpClientRequest();
  }
}

class TestHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return _createMockHttpClient();
  }
}

// 1x1 transparent PNG pixels
final transparentImage = [
  137,
  80,
  78,
  71,
  13,
  10,
  26,
  10,
  0,
  0,
  0,
  13,
  73,
  72,
  68,
  82,
  0,
  0,
  0,
  1,
  0,
  0,
  0,
  1,
  8,
  6,
  0,
  0,
  0,
  31,
  21,
  196,
  137,
  0,
  0,
  0,
  10,
  73,
  73,
  68,
  65,
  84,
  120,
  156,
  99,
  0,
  1,
  0,
  0,
  5,
  0,
  1,
  13,
  10,
  45,
  180,
  0,
  0,
  0,
  0,
  73,
  69,
  78,
  68,
  174,
  66,
  96,
  130,
];

HttpClient _createMockHttpClient() {
  return FakeHttpClient();
}

class MockStreamSubscription<T> extends Mock implements StreamSubscription<T> {}

void main() {
  late MockSupabaseClient mockClient;
  late MockGoTrueClient mockGoTrueClient;

  setUpAll(() {
    registerFallbackValue(AuthChangeEvent.initialSession);
    registerFallbackValue(Uri());
    HttpOverrides.global = TestHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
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
    // Use pumpAndSettle with a timeout (or specific pumps) to ensure animations complete
    // but avoid infinite loops if animations are indefinite.
    // Given the previous error, explicit pumps might be safer if there's a specific async operation.
    // However, pumpAndSettle is generally preferred if configured correctly.
    await tester.pumpAndSettle();

    expect(find.byType(MemberDashboardScreen), findsOneWidget);
  });
}
