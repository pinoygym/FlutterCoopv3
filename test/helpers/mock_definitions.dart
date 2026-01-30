import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Top-level Supabase mocks
class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilder<T> extends Mock
    implements PostgrestFilterBuilder<T> {}

class MockPostgrestTransformBuilder<T> extends Mock
    implements PostgrestTransformBuilder<T> {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockUser extends Mock implements User {}

class MockPostgrestFilterBuilderList extends Mock
    implements PostgrestFilterBuilder<List<Map<String, dynamic>>> {
  // Explicit override to ensure mocktail handles it correctly
  /*
  @override
  Future<R> then<R>(
      FutureOr<R> Function(List<Map<String, dynamic>> value) onValue,
      {Function? onError}) {
    return super.noSuchMethod(
      Invocation.method(#then, [onValue], {#onError: onError}),
      returnValue: Future<R>.value(),
    );
  }
  */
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
