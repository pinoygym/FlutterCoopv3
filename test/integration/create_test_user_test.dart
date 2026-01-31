// ignore_for_file: avoid_print
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Import this
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:loan_management_system/data/repositories/auth_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    print('Loading .env...');
    await dotenv.load(fileName: '.env');
    print('.env loaded.');

    // Mock SharedPreferences
    SharedPreferences.setMockInitialValues({});
    print('SharedPreferences mocked.');

    // Initialize Supabase (standard way)
    try {
      Supabase.instance.client;
      print('Supabase already initialized.');
    } catch (_) {
      await Supabase.initialize(
        url: dotenv.env['SUPABASE_URL']!,
        anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
        // No custom authOptions needed if we mock SharedPrefs
      );
      print('Supabase initialized.');
    }
  });

  test('Create and verify test user', () async {
    print('Starting test body...');
    final authRepository =
        AuthRepository(); // Default calls Supabase.instance.client
    const email = 'testmember@example.com';
    const password = '12345678';

    print('Attempting to sign up user: $email');

    try {
      await authRepository.signUp(
        email: email,
        password: password,
        data: {'name': 'Test Member'},
      );
      print('User signed up successfully.');
    } on AuthException catch (e) {
      if (e.message.contains('User already registered') ||
          e.code == 'user_already_exists') {
        print('User already exists. Attempting sign in...');
      } else {
        print('Signup failed with error: ${e.message} (Code: ${e.code})');
        rethrow;
      }
    } catch (e) {
      print('Signup failed with unexpected error: $e');
    }

    print('Attempting to sign in with password...');
    try {
      await authRepository.signIn(email: email, password: password);
      print('Sign in successful!');

      final session = authRepository.currentSession;
      expect(session, isNotNull);
      expect(session?.user.email, equals(email));
    } catch (e) {
      print('Sign in failed: $e');
      fail('Could not sign in with the test user credentials');
    }
  }, timeout: const Timeout(Duration(minutes: 2)));
}
