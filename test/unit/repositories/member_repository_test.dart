import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bpaco_coop_one/data/repositories/member_repository.dart';
import 'package:bpaco_coop_one/logic/cache_service.dart';

// Mocks
class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockCacheService extends Mock implements CacheService {}

// Fake that implements Future behaviors correctly
// ignore: must_be_immutable
class FakePostgrestFilterBuilderList extends Fake
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  Object? _response;
  bool _shouldThrow = false;
  Object _error = Exception('Generic Error');

  void setResponse(List<Map<String, dynamic>> data) {
    _response = data;
    _shouldThrow = false;
  }

  void setError(Object error) {
    _error = error;
    _shouldThrow = true;
  }

  @override
  Future<R> then<R>(
    FutureOr<R> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) {
    if (_shouldThrow) {
      if (onError != null) {
        return Future.error(_error).then((_) => onValue([]), onError: onError);
      }
      return Future.error(_error);
    }
    // Return a future that resolves to the result of onValue(_response)
    return Future.value(_response as List<Map<String, dynamic>>).then(onValue);
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = true,
    bool nullsFirst = false,
    String? referencedTable,
  }) {
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) {
    return this;
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(
    String filters, {
    String? referencedTable,
  }) {
    return this;
  }
}

// Fake for single response (if needed later, but getMembers uses List)
// For createMember (insert), it's usually PostgrestFilterBuilder<void> or similar depending on return.
// But MemberRepository.createMember uses insert(member).
// insert returns PostgrestFilterBuilder.

void main() {
  late MemberRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late FakePostgrestFilterBuilderList fakeFilterBuilderList;
  late MockCacheService mockCache;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    fakeFilterBuilderList = FakePostgrestFilterBuilderList();
    mockCache = MockCacheService();

    // Use dependency injection
    repository = MemberRepository(client: mockClient, cacheService: mockCache);

    // Setup default mock behavior
    when(() => mockClient.from(any())).thenAnswer((_) => mockQueryBuilder);

    // For select() calls - use thenAnswer because returned object implements Future
    when(
      () => mockQueryBuilder.select(any()),
    ).thenAnswer((_) => fakeFilterBuilderList);
    when(
      () => mockQueryBuilder.select(),
    ).thenAnswer((_) => fakeFilterBuilderList);

    // Default cache behavior
    when(() => mockCache.save(any(), any())).thenAnswer((_) async {});
    when(() => mockCache.get(any())).thenAnswer((_) async => null);

    // For insert explicitly
    when(
      () => mockQueryBuilder.insert(any()),
    ).thenAnswer((_) => fakeFilterBuilderList);
  });

  group('MemberRepository', () {
    final mockMembers = [
      {'id': 1, 'name': 'John Doe', 'email': 'john@example.com'},
    ];

    test('getMembers fetches from API and caches data', () async {
      // Arrange
      fakeFilterBuilderList.setResponse(mockMembers);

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
      fakeFilterBuilderList.setError(Exception('API Error'));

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
      fakeFilterBuilderList.setError(Exception('API Error'));
      when(() => mockCache.get(any())).thenAnswer((_) async => null);

      // Act & Assert
      expect(() => repository.getMembers(), throwsA(isA<Exception>()));
    });

    test('createMember calls insert', () async {
      // Arrange
      fakeFilterBuilderList.setResponse(
        [],
      ); // Insert usually returns null or data, we just need it to not error
      final newMember = {'name': 'Jane Doe'};

      // Act
      await repository.createMember(newMember);

      // Assert
      verify(() => mockClient.from('members')).called(1);
      verify(() => mockQueryBuilder.insert(newMember)).called(1);
    });
  });
}
