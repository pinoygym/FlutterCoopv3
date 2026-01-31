import 'package:shared_preferences/shared_preferences.dart';

/// Service for storing and retrieving user credentials locally
class CredentialsStorageService {
  static const String _keyEmail = 'remembered_email';
  static const String _keyPassword = 'remembered_password';
  static const String _keyRememberMe = 'remember_me';

  /// Save user credentials to local storage
  Future<void> saveCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyPassword, password);
    await prefs.setBool(_keyRememberMe, true);
  }

  /// Load saved credentials from local storage
  /// Returns a map with 'email' and 'password' keys, or null if no credentials are saved
  Future<Map<String, String>?> loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_keyRememberMe) ?? false;

    if (!rememberMe) {
      return null;
    }

    final email = prefs.getString(_keyEmail);
    final password = prefs.getString(_keyPassword);

    if (email != null && password != null) {
      return {'email': email, 'password': password};
    }

    return null;
  }

  /// Clear saved credentials from local storage
  Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyPassword);
    await prefs.setBool(_keyRememberMe, false);
  }

  /// Check if credentials are currently saved
  Future<bool> hasRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyRememberMe) ?? false;
  }
}
