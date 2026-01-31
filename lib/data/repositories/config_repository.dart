import 'base_repository.dart';

class ConfigRepository extends BaseRepository {
  ConfigRepository({super.client});

  Future<dynamic> getConfig(String key) async {
    return handleError(() async {
      final response = await client
          .from('app_config')
          .select('value')
          .eq('key', key)
          .maybeSingle();

      return response?['value'];
    });
  }

  Future<Map<String, dynamic>> getAllConfigs() async {
    return handleError(() async {
      final List<dynamic> response = await client
          .from('app_config')
          .select('key, value');
      return {for (var item in response) item['key'] as String: item['value']};
    });
  }
}
