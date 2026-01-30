import 'package:supabase_flutter/supabase_flutter.dart';

class UserService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Creates a test member with the given [email] and [password].
  /// It signs up the user via Supabase Auth and then inserts a corresponding
  /// record into the `members` table linking the auth user ID.
  Future<void> createTestMember({
    required String email,
    required String password,
    String name = 'Test Member',
  }) async {
    try {
      // Sign up the user
      final authResponse = await _client.auth.signUp(
        email: email,
        password: password,
      );

      final userId = authResponse.user?.id;
      if (userId == null) {
        throw Exception('Auth sign up succeeded but no user ID returned');
      }

      // Insert into members table linking the auth user
      await _client.from('members').insert({
        'name': name,
        'email': email,
        'role': 'MEMBER',
        'user_id': userId,
      });
    } catch (e) {
      throw Exception('Failed to create test member: $e');
    }
  }
}
