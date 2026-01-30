import 'base_repository.dart';

class DashboardRepository extends BaseRepository {
  DashboardRepository({super.client});

  /// Get dashboard statistics using RPC
  Future<Map<String, dynamic>> getDashboardStats() async {
    return handleError(() async {
      final response = await client.rpc('get_dashboard_stats');
      return Map<String, dynamic>.from(response);
    });
  }
}
