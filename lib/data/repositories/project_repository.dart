import 'base_repository.dart';

class ProjectRepository extends BaseRepository {
  ProjectRepository({super.client});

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

  // Tasks
  /// Get all tasks with member and project details
  Future<List<Map<String, dynamic>>> getAllTasksWithDetails() async {
    return handleError(() async {
      final response = await client
          .from('tasks')
          .select('*, members(*), projects(*)')
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    });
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

  /// Update a proposal
  Future<void> updateProposal(int id, Map<String, dynamic> proposal) async {
    return handleError(() async {
      await client.from('proposals').update(proposal).eq('id', id);
    });
  }
}
