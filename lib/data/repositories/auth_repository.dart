import 'package:supabase_flutter/supabase_flutter.dart';
import 'base_repository.dart';

class AuthRepository extends BaseRepository {
  AuthRepository({super.client});

  /// Stream of auth state changes
  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  /// Get current session
  Session? get currentSession => client.auth.currentSession;

  /// Sign Up with Email and Password
  Future<void> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return handleError(() async {
      await client.auth.signUp(email: email, password: password, data: data);
    });
  }

  /// Sign In with Email and Password
  Future<void> signIn({required String email, required String password}) async {
    return handleError(() async {
      await client.auth.signInWithPassword(email: email, password: password);
    });
  }

  /// Sign Out
  Future<void> signOut() async {
    return handleError(() async {
      await client.auth.signOut();
    });
  }

  /// Reset Password
  Future<void> resetPassword(String email) async {
    return handleError(() async {
      await client.auth.resetPasswordForEmail(email);
    });
  }
}
