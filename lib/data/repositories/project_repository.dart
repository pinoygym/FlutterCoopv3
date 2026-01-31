import 'base_repository.dart';
import '../../logic/cache_service.dart';

class ProjectRepository extends BaseRepository {
  final _cache = CacheService();
  ProjectRepository({super.client});

  static const String _projectsCacheKey = 'projects_list_';
  static const String _tasksCacheKey = 'all_tasks';
  static const String _proposalsCacheKey = 'proposals_list_';

  Future<List<Map<String, dynamic>>> getProjects({
    int page = 0,
    int limit = 20,
    String? searchQuery,
  }) async {
    final cacheKey = '${_projectsCacheKey}page_${page}_limit_$limit';
    try {
      var query = client
          .from('projects')
          .select('*, members!projects_leader_id_fkey(*)');

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('name', '%$searchQuery%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);

      if (searchQuery == null || searchQuery.isEmpty) {
        await _cache.save(cacheKey, data);
      }
      return data;
    } catch (e) {
      if (searchQuery == null || searchQuery.isEmpty) {
        final cached = await _cache.get(cacheKey);
        if (cached != null) return List<Map<String, dynamic>>.from(cached);
      }
      rethrow;
    }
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

  /// Get a single project by ID with leader details
  Future<Map<String, dynamic>> getProjectById(int id) async {
    return handleError(() async {
      final response = await client
          .from('projects')
          .select('*, members!projects_leader_id_fkey(*)')
          .eq('id', id)
          .single();
      return response;
    });
  }

  /// Get tasks with member and project details with pagination
  Future<List<Map<String, dynamic>>> getTasksWithDetails({
    int page = 0,
    int limit = 20,
  }) async {
    final cacheKey = '${_tasksCacheKey}_page_${page}_limit_$limit';
    try {
      final response = await client
          .from('tasks')
          .select('*, members(*), projects(*)')
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);
      await _cache.save(cacheKey, data);
      return data;
    } catch (e) {
      final cached = await _cache.get(cacheKey);
      if (cached != null) return List<Map<String, dynamic>>.from(cached);
      rethrow;
    }
  }

  /// Get tasks for a specific project
  Future<List<Map<String, dynamic>>> getTasksForProject(int projectId) async {
    return handleError(() async {
      final response = await client
          .from('tasks')
          .select('*, members(*)')
          .eq('project_id', projectId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Create a new task
  Future<void> createTask(Map<String, dynamic> task) async {
    return handleError(() async {
      await client.from('tasks').insert(task);
    });
  }

  /// Update a task
  Future<void> updateTask(int id, Map<String, dynamic> task) async {
    return handleError(() async {
      await client.from('tasks').update(task).eq('id', id);
    });
  }

  /// Delete a task
  Future<void> deleteTask(int id) async {
    return handleError(() async {
      await client.from('tasks').delete().eq('id', id);
    });
  }

  // Proposals
  Future<List<Map<String, dynamic>>> getProposals({
    int page = 0,
    int limit = 20,
    String? searchQuery,
  }) async {
    final cacheKey = '${_proposalsCacheKey}page_${page}_limit_$limit';
    try {
      var query = client.from('proposals').select();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.ilike('title', '%$searchQuery%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);

      if (searchQuery == null || searchQuery.isEmpty) {
        await _cache.save(cacheKey, data);
      }
      return data;
    } catch (e) {
      if (searchQuery == null || searchQuery.isEmpty) {
        final cached = await _cache.get(cacheKey);
        if (cached != null) return List<Map<String, dynamic>>.from(cached);
      }
      rethrow;
    }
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

  /// Update a proposal
  Future<void> updateProposal(int id, Map<String, dynamic> proposal) async {
    return handleError(() async {
      await client.from('proposals').update(proposal).eq('id', id);
    });
  }
}
