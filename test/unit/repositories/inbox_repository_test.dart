import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/data/repositories/inbox_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late InboxRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late MockPostgrestFilterBuilderList mockFilterBuilderList;
  late MockGoTrueClient mockAuth;
  late MockUser mockUser;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilderList = MockPostgrestFilterBuilderList();
    mockAuth = MockGoTrueClient();
    mockUser = MockUser();

    SharedPreferences.setMockInitialValues({});
    repository = InboxRepository(client: mockClient);

    when(() => mockClient.auth).thenAnswer((_) => mockAuth);
    when(() => mockAuth.currentUser).thenAnswer((_) => mockUser);
    when(() => mockUser.id).thenAnswer((_) => 'user-123');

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
      {'id': 101, 'subject': 'Hello', 'body': 'World'},
    ];

    test('getMessages fetches from API', () async {
      final mockMapBuilder = MockPostgrestTransformBuilderMap();
      when(
        () => mockFilterBuilderList.single(),
      ).thenAnswer((_) => mockMapBuilder);
      when(() => mockMapBuilder.then(any())).thenAnswer((inv) async {
        final cb = inv.positionalArguments[0] as dynamic;
        return cb({'id': 1});
      });

      when(() => mockFilterBuilderList.then(any())).thenAnswer((
        invocation,
      ) async {
        final callback = invocation.positionalArguments[0] as dynamic;
        return callback(mockMessages);
      });

      final result = await repository.getMessages();
      expect(result, equals(mockMessages));
    });

    test('getUnreadMessageCount returns count', () async {
      final mockMapBuilder = MockPostgrestTransformBuilderMap();
      when(
        () => mockFilterBuilderList.single(),
      ).thenAnswer((_) => mockMapBuilder);
      when(() => mockMapBuilder.then(any())).thenAnswer((inv) async {
        final cb = inv.positionalArguments[0] as dynamic;
        return cb({'id': 1});
      });

      final mockUnread = [
        {'id': 1},
        {'id': 2},
      ];

      when(() => mockFilterBuilderList.then(any())).thenAnswer((inv) async {
        final cb = inv.positionalArguments[0] as dynamic;
        return cb(mockUnread);
      });

      final result = await repository.getUnreadMessageCount();
      expect(result, equals(2));
    });
  });
}
