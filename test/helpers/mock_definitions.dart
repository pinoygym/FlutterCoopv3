import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';

// Top-level Supabase mocks
class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilder<T> extends Mock
    implements PostgrestFilterBuilder<T> {}

class MockPostgrestTransformBuilder<T> extends Mock
    implements PostgrestTransformBuilder<T> {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockUser extends Mock implements User {}

class FakePostgrestFilterBuilderList
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  final List<Map<String, dynamic>> _data;

  FakePostgrestFilterBuilderList([this._data = const []]);

  @override
  Future<R> then<R>(
    FutureOr<R> Function(List<Map<String, dynamic>> value) onValue, {
    Function? onError,
  }) {
    try {
      final result = onValue(_data);
      return Future.value(result);
    } catch (e) {
      if (onError != null) {
        return Future.value(onError(e));
      }
      rethrow;
    }
  }

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> order(
    String column, {
    bool ascending = false,
    bool nullsFirst = false,
    String? referencedTable,
  }) => this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> range(
    int from,
    int to, {
    String? referencedTable,
  }) => this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> ilike(
    String column,
    String pattern,
  ) => this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> eq(
    String column,
    Object value,
  ) => this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> or(
    String filter, {
    String? referencedTable,
  }) => this;

  @override
  PostgrestFilterBuilder<List<Map<String, dynamic>>> neq(
    String column,
    Object value,
  ) => this;

  @override
  dynamic noSuchMethod(Invocation invocation) => this;
}

class MockPostgrestFilterBuilderMap extends Mock
    implements
        PostgrestFilterBuilder<Map<String, dynamic>>,
        Future<Map<String, dynamic>> {}

class MockPostgrestTransformBuilderMap extends Mock
    implements
        PostgrestTransformBuilder<Map<String, dynamic>>,
        Future<Map<String, dynamic>> {}

class MockPostgrestTransformBuilderMapNullable extends Mock
    implements
        PostgrestTransformBuilder<Map<String, dynamic>?>,
        Future<Map<String, dynamic>?> {}

class MockPostgrestTransformBuilderDynamic extends Mock
    implements PostgrestTransformBuilder<dynamic>, Future<dynamic> {}

// Helper to setup basic Supabase mock chain
void setupSupabaseMock(
  MockSupabaseClient client,
  MockSupabaseQueryBuilder queryBuilder,
) {
  when(() => client.from(any())).thenReturn(queryBuilder);
}
