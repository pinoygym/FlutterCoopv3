import 'base_repository.dart';
import '../../logic/cache_service.dart';

class MemberRepository extends BaseRepository {
  MemberRepository({super.client, CacheService? cacheService})
    : _cache = cacheService ?? CacheService();

  final CacheService _cache;
  static const String _membersCacheKey = 'members_list_';

  Future<List<Map<String, dynamic>>> getMembers({
    int page = 0,
    int limit = 20,
    String? searchQuery,
  }) async {
    final cacheKey = '${_membersCacheKey}page_${page}_limit_$limit';
    try {
      var query = client.from('members').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or(
          'name.ilike.%$searchQuery%,email.ilike.%$searchQuery%',
        );
      }

      final response = await query
          .order('name', ascending: true)
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);

      // Only cache if not searching
      if (searchQuery == null || searchQuery.isEmpty) {
        await _cache.save(cacheKey, data);
      }
      return data;
    } catch (e) {
      print('MemberRepository caught error: $e');
      if (searchQuery == null || searchQuery.isEmpty) {
        final cached = await _cache.get(cacheKey);
        if (cached != null) return List<Map<String, dynamic>>.from(cached);
      }
      print('MemberRepository rethrowing error');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getMemberById(int id) async {
    return handleError(() async {
      final response = await client
          .from('members')
          .select()
          .eq('id', id)
          .single();
      return response;
    });
  }

  Future<void> createMember(Map<String, dynamic> member) async {
    return handleError(() async {
      await client.from('members').insert(member);
    });
  }

  Future<void> updateMember(int id, Map<String, dynamic> member) async {
    return handleError(() async {
      await client.from('members').update(member).eq('id', id);
    });
  }

  Future<void> deleteMember(int id) async {
    return handleError(() async {
      await client.from('members').delete().eq('id', id);
    });
  }
}
