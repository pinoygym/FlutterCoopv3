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

class _GlobalTaskList extends ConsumerWidget {
  const _GlobalTaskList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: ref.read(projectRepositoryProvider).getAllTasksWithDetails(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final tasks = snapshot.data ?? [];

        if (tasks.isEmpty) {
          return const Center(child: Text('No tasks found'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            final member = task['members'];
            final project = task['projects'];

            final assigneeName = member != null ? member['name'] : 'Unassigned';
            final projectTitle = project != null
                ? project['title']
                : 'Unknown Project';
            final status = task['status'] as String? ?? 'TODO';

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: ListTile(
                leading: Icon(
                  status == 'DONE' ? Icons.check_circle : Icons.circle_outlined,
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
                subtitle: Text('$projectTitle • Assigned to: $assigneeName'),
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
                          // Refresh UI
                          if (context.mounted) {
                            (context as Element).markNeedsBuild();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error updating task: $e'),
                              ),
                            );
                          }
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
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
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
                            // Refresh UI
                            if (context.mounted) {
                              (context as Element).markNeedsBuild();
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Error: $e')),
                              );
                            }
                          }
                        }
                      },
                    ),
                  ],
                ),
                onTap: () async {
                  // Navigate to project detail
                  if (task['project_id'] != null) {
                    try {
                      final repository = ref.read(projectRepositoryProvider);
                      final projectData = await repository.getProjectById(
                        task['project_id'],
                      );

                      if (context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ProjectDetailScreen(project: projectData),
                          ),
                        );
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Could not load project: $e')),
                        );
                      }
                    }
                  }
                },
              ),
            );
          },
        );
      },
    );
  }
}
