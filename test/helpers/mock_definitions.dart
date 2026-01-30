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
    implements
        PostgrestFilterBuilder<List<Map<String, dynamic>>>,
        Future<List<Map<String, dynamic>>> {}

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
