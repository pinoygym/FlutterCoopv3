import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:loan_management_system/data/repositories/member_dashboard_repository.dart';

// Mocks
class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockUser extends Mock implements User {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilderList extends Mock
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {}

class MockPostgrestTransformBuilderMap extends Mock
    implements PostgrestTransformBuilder<Map<String, dynamic>?> {}

void main() {
  late MemberDashboardRepository repository;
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

    repository = MemberDashboardRepository(client: mockClient);

    // Mock Auth
    when(() => mockClient.auth).thenReturn(mockAuth);
    when(() => mockAuth.currentUser).thenReturn(mockUser);
    when(() => mockUser.id).thenReturn('user-123');

    // Mock Query Chain
    // Using thenAnswer even for builders if they implement Future to be safe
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
      () => mockFilterBuilderList.limit(any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.maybeSingle(),
    ).thenAnswer((_) => mockTransformBuilderMap);
  });

  group('MemberDashboardRepository', () {
    test('getMemberLands returns list of lands', () async {
      final mockData = [
        {'id': 1, 'name': 'Land A'},
      ];

      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockData);
        }
        return Future.value(mockData);
      });

      final result = await repository.getMemberLands();

      expect(result.length, 1);
      expect(result[0]['name'], 'Land A');
    });

    test('getMemberTransactions returns transactions', () async {
      final mockData = [
        {'id': 1, 'amount': 100.0},
      ];

      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockData);
        }
        return Future.value(mockData);
      });

      final result = await repository.getMemberTransactions(limit: 5);

      expect(result.length, 1);
    });

    test('getCurrentMemberProfile returns profile', () async {
      final mockData = {'id': 'member-123', 'name': 'John Doe'};

      when(() => mockTransformBuilderMap.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        if (callback is Function(Map<String, dynamic>?)) {
          callback(mockData);
        }
        return Future.value(mockData);
      });

      final result = await repository.getCurrentMemberProfile();

      expect(result?['name'], 'John Doe');
    });
  });
}
