import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:developer' as developer;

abstract class BaseRepository {
  final SupabaseClient client;

  BaseRepository({SupabaseClient? client})
    : client = client ?? Supabase.instance.client;

  /// Common error handling wrapper with logging
  Future<T> handleError<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PostgrestException catch (e) {
      developer.log(
        'Supabase Database Error: ${e.message}',
        error: e,
        name: 'Repository',
      );
      throw 'Database Error: ${e.message}';
    } on AuthException catch (e) {
      developer.log(
        'Supabase Auth Error: ${e.message}',
        error: e,
        name: 'Repository',
      );
      throw 'Auth Error: ${e.message}';
    } catch (e) {
      developer.log('Unexpected Error: $e', error: e, name: 'Repository');
      throw 'Unexpected Error: $e';
    }
  }
}
