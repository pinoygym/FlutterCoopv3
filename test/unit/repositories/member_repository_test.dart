import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:loan_management_system/data/repositories/member_repository.dart';
import 'package:loan_management_system/logic/cache_service.dart';

// Mocks
class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class FakePostgrestFilterBuilderList extends Mock
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {}

class MockCacheService extends Mock implements CacheService {}

void main() {
  late MemberRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late FakePostgrestFilterBuilderList mockFilterBuilderList;
  late MockCacheService mockCache;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilderList = FakePostgrestFilterBuilderList();
    mockCache = MockCacheService();

    // Use dependency injection
    repository = MemberRepository(client: mockClient, cacheService: mockCache);

    // Setup default mock behavior
    when(() => mockClient.from(any())).thenAnswer((_) => mockQueryBuilder);
    when(
      () => mockQueryBuilder.select(any()),
    ).thenAnswer((_) => mockFilterBuilderList);
    when(
      () => mockQueryBuilder.select(),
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

    // Default cache behavior
    when(() => mockCache.save(any(), any())).thenAnswer((_) async {});
    when(() => mockCache.get(any())).thenAnswer((_) async => null);
  });

  group('MemberRepository', () {
    final mockMembers = [
      {'id': 1, 'name': 'John Doe', 'email': 'john@example.com'},
    ];

    test('getMembers fetches from API and caches data', () async {
      // Arrange
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0];
        return callback(mockMembers);
      });

      // Act
      final result = await repository.getMembers();

      // Assert
      expect(result, equals(mockMembers));
      verify(() => mockClient.from('members')).called(1);
      verify(() => mockCache.save(any(), mockMembers)).called(1);
    });

    test('getMembers returns cached data when API fails', () async {
      // Arrange
      // Mock API failure
      when(() => mockFilterBuilderList.then(any())).thenThrow('API Error');

      // Mock Cache hit
      when(() => mockCache.get(any())).thenAnswer((_) async => mockMembers);

      // Act
      final result = await repository.getMembers();

      // Assert
      expect(result, equals(mockMembers));
      verify(() => mockClient.from('members')).called(1);
      verify(() => mockCache.get(any())).called(1);
    });

    test('getMembers throws when API fails and no cache exists', () async {
      // Arrange
      when(
        () => mockFilterBuilderList.then(any()),
      ).thenThrow(Exception('API Error'));
      when(() => mockCache.get(any())).thenAnswer((_) async => null);

      // Act & Assert
      expect(() => repository.getMembers(), throwsA(isA<Exception>()));
    });
  });
}
