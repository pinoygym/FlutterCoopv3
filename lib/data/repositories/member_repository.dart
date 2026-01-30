import 'base_repository.dart';

class MemberRepository extends BaseRepository {
  MemberRepository({super.client});

  Future<List<Map<String, dynamic>>> getMembers({
    int page = 0,
    int limit = 20,
    String? searchQuery,
  }) async {
    return handleError(() async {
      var query = client.from('members').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or(
          'name.ilike.%$searchQuery%,email.ilike.%$searchQuery%',
        );
      }

      final response = await query
          .order('name', ascending: true)
          .range(page * limit, (page + 1) * limit - 1);

      return List<Map<String, dynamic>>.from(response);
    });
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
