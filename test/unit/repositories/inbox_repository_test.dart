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

    when(() => mockClient.auth).thenReturn(mockAuth);
    when(() => mockAuth.currentUser).thenReturn(mockUser);
    when(() => mockUser.id).thenReturn('user-123');

    when(() => mockClient.from(any())).thenReturn(mockQueryBuilder);
    when(
      () => mockQueryBuilder.select(any()),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.or(any()),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.order(
        any(),
        ascending: any(named: 'ascending'),
      ),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.range(any(), any()),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.eq(any(), any()),
    ).thenReturn(mockFilterBuilderList);
    // when(() => mockFilterBuilderList.single()).thenAnswer((_) async => {'id': 1});
    // single() returns builder.
    // However, for implementation pragmatic, we can just assume getMessages logic:
    // It calls select('id').eq(...).single(). This returns a Map.
    // Member lookup returns Map.
  });

  group('InboxRepository', () {
    final mockMessages = [
      {'id': 101, 'subject': 'Hello', 'body': 'World'},
    ];

    test('getMessages fetches from API', () async {
      // Mock member lookup chain
      // .single() logic validation:
      // In the code: .single() returns Map.
      // We will Mock single() to return a Map-returning Builder? Or simulate exception if result count!=1?
      // Mocktail issue: single() returns TransformBuilder<Map>.

      final mockMapBuilder = MockPostgrestTransformBuilderMap();
      when(() => mockFilterBuilderList.single()).thenReturn(mockMapBuilder);
      when(() => mockMapBuilder.then(any())).thenAnswer((inv) {
        final cb = inv.positionalArguments[0];
        return cb({'id': 1}); // Member ID 1
      });

      // Mock messages fetch chain
      // It calls .select()...range().
      // This returns mockFilterBuilderList.
      // The `then` call happens on this builder.
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0];
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockMessages);
        }
        return Future.value(mockMessages);
      });

      final result = await repository.getMessages();
      expect(result, equals(mockMessages));
    });

    test('getUnreadMessageCount returns count', () async {
      // Mock member lookup
      final mockMapBuilder = MockPostgrestTransformBuilderMap();
      when(() => mockFilterBuilderList.single()).thenReturn(mockMapBuilder);
      when(() => mockMapBuilder.then(any())).thenAnswer((inv) {
        final cb = inv.positionalArguments[0];
        return cb({'id': 1});
      });

      final mockUnread = [
        {'id': 1},
        {'id': 2},
      ];
      // isFilter returns FilterBuilderList
      when(
        () => mockFilterBuilderList.isFilter(any(), any()),
      ).thenReturn(mockFilterBuilderList);

      // Then logic
      when(() => mockFilterBuilderList.then(any())).thenAnswer((inv) {
        final cb = inv.positionalArguments[0];
        return cb(mockUnread);
      });

      final result = await repository.getUnreadMessageCount();
      expect(result, equals(2));
    });
  });
}
