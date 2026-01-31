import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/data/repositories/inbox_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late InboxRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late FakePostgrestFilterBuilderList mockFilterBuilderList;
  late MockGoTrueClient mockAuth;
  late MockUser mockUser;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilderList = FakePostgrestFilterBuilderList();
    mockAuth = MockGoTrueClient();
    mockUser = MockUser();

    SharedPreferences.setMockInitialValues({});
    repository = InboxRepository(client: mockClient);

    when(() => mockClient.auth).thenAnswer((_) => mockAuth);
    when(() => mockAuth.currentUser).thenAnswer((_) => mockUser);
    when(() => mockUser.id).thenAnswer((_) => 'user-123');

    // Using thenAnswer for all chained methods to avoid mocktail Future detection issues
    when(() => mockClient.from(any())).thenAnswer((_) => mockQueryBuilder);
    when(
      () => mockQueryBuilder.select(any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.or(any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.order(
        any(),
        ascending: any(named: 'ascending'),
      ),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.range(any(), any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.eq(any(), any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.isFilter(any(), any()),
    ).thenAnswer((_) => mockFilterBuilderList);
  });

  group('InboxRepository', () {
    final mockMessages = [
      {'id': 1, 'subject': 'Test', 'body': 'Test Body'},
    ];

    test('getMessages fetches from API', () async {
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        final result = callback(mockMessages);
        return result is Future ? result : Future.value(result);
      });

      final result = await repository.getMessages();
      expect(result, equals(mockMessages));
    });

    test('getUnreadMessageCount returns count', () async {
      final mockUnread = [
        {'id': 1},
        {'id': 2},
      ];

      when(() => mockFilterBuilderList.then(any())).thenAnswer((inv) {
        final cb = inv.positionalArguments[0] as dynamic;
        final result = cb(mockUnread);
        return result is Future ? result : Future.value(result);
      });

      final result = await repository.getUnreadMessageCount();
      expect(result, equals(2));
    });
  });
}
