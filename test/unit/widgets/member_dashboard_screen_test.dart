import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/features/member_dashboard/screens/member_dashboard_screen.dart';
import 'package:loan_management_system/providers/data_providers.dart';
import 'package:loan_management_system/data/repositories/member_dashboard_repository.dart';
import 'package:loan_management_system/data/repositories/inbox_repository.dart';

// Mocks
class MockMemberDashboardRepository extends Mock
    implements MemberDashboardRepository {}

class MockInboxRepository extends Mock implements InboxRepository {}

class MockHttpClient extends Mock implements HttpClient {}

class MockHttpClientRequest extends Mock implements HttpClientRequest {}

class MockHttpClientResponse extends Mock implements HttpClientResponse {}

class MockHttpHeaders extends Mock implements HttpHeaders {}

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

MockHttpClient _createMockHttpClient() {
  final client = MockHttpClient();
  final request = MockHttpClientRequest();
  final response = MockHttpClientResponse();
  final headers = MockHttpHeaders();

  when(() => client.getUrl(any())).thenAnswer((_) async => request);
  when(() => request.headers).thenReturn(headers);
  when(() => request.close()).thenAnswer((_) async => response);
  when(() => response.statusCode).thenReturn(200);
  when(() => response.contentLength).thenReturn(transparentImage.length);
  when(
    () => response.compressionState,
  ).thenReturn(HttpClientResponseCompressionState.notCompressed);

  // Return the mock image bytes
  when(
    () => response.listen(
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

  return client;
}

class MockStreamSubscription<T> extends Mock implements StreamSubscription<T> {}

void main() {
  late MockMemberDashboardRepository mockMemberRepo;
  late MockInboxRepository mockInboxRepo;

  setUpAll(() {
    HttpOverrides.global = TestHttpOverrides();
    registerFallbackValue(Uri());
  });

  setUp(() {
    mockMemberRepo = MockMemberDashboardRepository();
    mockInboxRepo = MockInboxRepository();

    when(() => mockMemberRepo.getCurrentMemberProfile()).thenAnswer(
      (_) async => {
        'id': 'member-123',
        'user_id': 'user-123',
        'name': 'Test User',
        'role': 'Farmer',
        'wallet_balance': 1000.0,
        'savings_balance': 500.0,
        'profile_image': null,
      },
    );
    when(() => mockMemberRepo.getMemberLands()).thenAnswer((_) async => []);
    when(
      () => mockMemberRepo.getMemberTransactions(limit: any(named: 'limit')),
    ).thenAnswer((_) async => []);
    when(
      () => mockMemberRepo.streamTransactions(),
    ).thenAnswer((_) => Stream.value([]));

    when(
      () => mockInboxRepo.getUnreadCountStream(),
    ).thenAnswer((_) => Stream.value(0));
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        memberDashboardRepositoryProvider.overrideWithValue(mockMemberRepo),
        inboxRepositoryProvider.overrideWithValue(mockInboxRepo),
      ],
      child: const MaterialApp(home: MemberDashboardScreen()),
    );
  }

  group('MemberDashboardScreen', () {
    testWidgets('renders loading state then dashboard', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('My Portal'), findsWidgets);
      expect(find.text('Test User'), findsWidgets);
    });
  });
}
