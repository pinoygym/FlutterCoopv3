import 'base_repository.dart';
import '../../logic/cache_service.dart';

class DashboardRepository extends BaseRepository {
  final _cache = CacheService();
  DashboardRepository({super.client});

  static const String _statsCacheKey = 'dashboard_stats';

  /// Get dashboard statistics using RPC
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await client.rpc('get_dashboard_stats');
      final data = Map<String, dynamic>.from(response);

      // Update cache on success
      await _cache.save(_statsCacheKey, data);

      return data;
    } catch (e) {
      // Try to load from cache on failure
      final cachedData = await _cache.get(_statsCacheKey);
      if (cachedData != null) {
        return Map<String, dynamic>.from(cachedData);
      }

      // If no cache, propagate error via the standard handler logic if possible
      // or just throw since we already caught the specific error
      throw 'Connection error. No cached data available.';
    }
  }
}
