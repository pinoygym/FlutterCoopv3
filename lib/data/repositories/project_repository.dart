import 'base_repository.dart';

class ProjectRepository extends BaseRepository {
  Future<List<Map<String, dynamic>>> getProjects({
    int page = 0,
    int limit = 20,
    String? searchQuery,
  }) async {
    return handleError(() async {
      var query = client
          .from('projects')
          .select('*, members!projects_leader_id_fkey(*)');

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('name', '%$searchQuery%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> createProject(Map<String, dynamic> project) async {
    return handleError(() async {
      await client.from('projects').insert(project);
    });
  }

  Future<void> updateProject(int id, Map<String, dynamic> project) async {
    return handleError(() async {
      await client.from('projects').update(project).eq('id', id);
    });
  }

  Future<void> deleteProject(int id) async {
    return handleError(() async {
      await client.from('projects').delete().eq('id', id);
    });
  }

  // Proposals
  Future<List<Map<String, dynamic>>> getProposals({
    int page = 0,
    int limit = 20,
    String? searchQuery,
  }) async {
    return handleError(() async {
      var query = client.from('proposals').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('title', '%$searchQuery%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  Future<void> createProposal(Map<String, dynamic> proposal) async {
    return handleError(() async {
      await client.from('proposals').insert(proposal);
    });
  }

  Future<void> deleteProposal(int id) async {
    return handleError(() async {
      await client.from('proposals').delete().eq('id', id);
    });
  }
}
