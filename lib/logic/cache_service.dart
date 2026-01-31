import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:developer' as developer;

class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  static const String _prefix = 'cooplink_cache_';

  /// Save data to local storage
  Future<void> save(String key, dynamic data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String jsonData = json.encode(data);
      await prefs.setString('$_prefix$key', jsonData);
      developer.log('Cached data for key: $key', name: 'CacheService');
    } catch (e) {
      developer.log(
        'Error saving to cache: $e',
        name: 'CacheService',
        error: e,
      );
    }
  }

  /// Retrieve data from local storage
  Future<dynamic> get(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? jsonData = prefs.getString('$_prefix$key');
      if (jsonData == null) return null;
      return json.decode(jsonData);
    } catch (e) {
      developer.log(
        'Error reading from cache: $e',
        name: 'CacheService',
        error: e,
      );
      return null;
    }
  }

  /// Clear a specific cache entry
  Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$key');
  }

  /// Clear all app cache
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_prefix));
    for (final key in keys) {
      await prefs.remove(key);
    }
  }
}
