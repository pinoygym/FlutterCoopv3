import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:loan_management_system/data/repositories/inbox_repository.dart';

// Mocks
class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockUser extends Mock implements User {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilderList extends Mock
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {}

class MockPostgrestTransformBuilderMap extends Mock
    implements PostgrestTransformBuilder<Map<String, dynamic>> {}

void main() {
  late InboxRepository repository;
  late MockSupabaseClient mockClient;
  late MockGoTrueClient mockAuth;
  late MockUser mockUser;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late MockPostgrestFilterBuilderList mockFilterBuilderList;
  late MockPostgrestTransformBuilderMap mockTransformBuilderMap;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockAuth = MockGoTrueClient();
    mockUser = MockUser();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilderList = MockPostgrestFilterBuilderList();
    mockTransformBuilderMap = MockPostgrestTransformBuilderMap();

    repository = InboxRepository(client: mockClient);

    // Mock Auth
    when(() => mockClient.auth).thenReturn(mockAuth);
    when(() => mockAuth.currentUser).thenReturn(mockUser);
    when(() => mockUser.id).thenReturn('user-123');

    // ALL Supabase builders should use thenAnswer
    when(() => mockClient.from(any())).thenAnswer((_) => mockQueryBuilder);
    when(
      () => mockQueryBuilder.select(any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockQueryBuilder.select(),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.eq(any(), any()),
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
      () => mockFilterBuilderList.or(any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.isFilter(any(), any()),
    ).thenAnswer((_) => mockFilterBuilderList);
  });

  group('InboxRepository', () {
    test('getMessages returns messages', () async {
      // Step 1: Mock getting member ID
      when(
        () => mockFilterBuilderList.single(),
      ).thenAnswer((_) => mockTransformBuilderMap);
      when(() => mockTransformBuilderMap.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(Map<String, dynamic>)) {
          callback({'id': 'member-123'});
        }
        return Future.value({'id': 'member-123'});
      });

      // Step 2: Mock messages fetch
      final mockMessages = [
        {'id': 'msg-1', 'subject': 'Hello'},
      ];
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockMessages);
        }
        return Future.value(mockMessages);
      });

      final result = await repository.getMessages();

      expect(result.length, 1);
      expect(result[0]['subject'], 'Hello');
    });

    test('getUnreadMessageCount returns count', () async {
      when(() => mockTransformBuilderMap.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(Map<String, dynamic>)) {
          callback({'id': 'member-123'});
        }
        return Future.value({'id': 'member-123'});
      });
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final mockData = [
          {'id': 1},
          {'id': 2},
        ];
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockData);
        }
        return Future.value(mockData);
      });

      final count = await repository.getUnreadMessageCount();

      expect(count, 2);
    });

    test('getNotifications returns notifications', () async {
      final mockData = [
        {'id': 'notif-1'},
      ];
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockData);
        }
        return Future.value(mockData);
      });

      final result = await repository.getNotifications();

      expect(result.length, 1);
      verify(() => mockClient.from('notifications')).called(1);
    });
  });
}
