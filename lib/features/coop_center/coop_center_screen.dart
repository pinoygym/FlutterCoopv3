import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'project_list_screen.dart';
import 'proposal_list_screen.dart';
import 'project_detail_screen.dart';
import '../../providers/data_providers.dart';

class CoopCenterScreen extends ConsumerStatefulWidget {
  const CoopCenterScreen({super.key});

  @override
  ConsumerState<CoopCenterScreen> createState() => _CoopCenterScreenState();
}

class _CoopCenterScreenState extends ConsumerState<CoopCenterScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coop Center'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Projects', icon: Icon(Icons.work)),
            Tab(text: 'Tasks', icon: Icon(Icons.check_box)),
            Tab(text: 'Proposals', icon: Icon(Icons.how_to_vote)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const ProjectListScreen(),
          const _GlobalTaskList(),
          const ProposalListScreen(),
        ],
      ),
    );
  }
}

class _GlobalTaskList extends ConsumerStatefulWidget {
  const _GlobalTaskList();

  @override
  ConsumerState<_GlobalTaskList> createState() => _GlobalTaskListState();
}

class _GlobalTaskListState extends ConsumerState<_GlobalTaskList> {
  final List<Map<String, dynamic>> _tasks = [];
  final ScrollController _scrollController = ScrollController();

  int _page = 0;
  final int _limit = 20;
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchTasks();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _fetchTasks();
    }
  }

  Future<void> _fetchTasks({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      setState(() {
        _page = 0;
        _tasks.clear();
        _hasMore = true;
      });
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(projectRepositoryProvider);
      final newTasks = await repository.getTasksWithDetails(
        page: _page,
        limit: _limit,
      );

      if (mounted) {
        setState(() {
          _tasks.addAll(newTasks);
          _isLoading = false;
          _hasMore = newTasks.length == _limit;
          _page++;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => _fetchTasks(refresh: true),
      child: _tasks.isEmpty && _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
          ? const Center(child: Text('No tasks found'))
          : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(8),
              itemCount: _tasks.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _tasks.length) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final task = _tasks[index];
                final member = task['members'];
                final project = task['projects'];

                final assigneeName = member != null
                    ? member['name']
                    : 'Unassigned';
                final projectTitle = project != null
                    ? project['title']
                    : 'Unknown Project';
                final status = task['status'] as String? ?? 'TODO';

                return Card(
                  elevation: 2,
                  margin: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 8,
                  ),
                  child: ListTile(
                    leading: Icon(
                      status == 'DONE'
                          ? Icons.check_circle
                          : Icons.circle_outlined,
                      color: status == 'DONE' ? Colors.green : Colors.grey,
                    ),
                    title: Text(
                      task['title'] as String? ?? 'Untitled Task',
                      style: TextStyle(
                        decoration: status == 'DONE'
                            ? TextDecoration.lineThrough
                            : null,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '$projectTitle • Assigned to: $assigneeName',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Checkbox(
                          value: status == 'DONE',
                          onChanged: (value) async {
                            try {
                              final repository = ref.read(
                                projectRepositoryProvider,
                              );
                              await repository.updateTask(task['id'], {
                                'status': value == true ? 'DONE' : 'TODO',
                              });
                              _fetchTasks(refresh: true);
                            } catch (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error updating task: $e'),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.grey,
                          ),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete Task'),
                                content: const Text(
                                  'Are you sure you want to delete this task?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text(
                                      'Delete',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              try {
                                final repository = ref.read(
                                  projectRepositoryProvider,
                                );
                                await repository.deleteTask(task['id']);
                                _fetchTasks(refresh: true);
                              } catch (e) {
                                if (!mounted) return;
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error: $e')),
                                );
                              }
                            }
                          },
                        ),
                      ],
                    ),
                    onTap: () async {
                      if (task['project_id'] != null) {
                        try {
                          final repository = ref.read(
                            projectRepositoryProvider,
                          );
                          final projectData = await repository.getProjectById(
                            task['project_id'],
                          );

                          if (!mounted) return;
                          if (!context.mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProjectDetailScreen(project: projectData),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Could not load project: $e'),
                            ),
                          );
                        }
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
