import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'project_list_screen.dart';
import 'proposal_list_screen.dart';
import 'project_detail_screen.dart';
import '../../database/supabase_service.dart';

class CoopCenterScreen extends StatefulWidget {
  const CoopCenterScreen({super.key});

  @override
  State<CoopCenterScreen> createState() => _CoopCenterScreenState();
}

class _CoopCenterScreenState extends State<CoopCenterScreen>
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
          _GlobalTaskList(),
          const ProposalListScreen(),
        ],
      ),
    );
  }
}

class _GlobalTaskList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: Supabase.instance.client
          .from('tasks')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false),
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

        return FutureBuilder<List<Map<String, dynamic>>>(
          future: _enrichTasksWithRelations(tasks),
          builder: (context, enrichedSnapshot) {
            if (!enrichedSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final enrichedTasks = enrichedSnapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: enrichedTasks.length,
              itemBuilder: (context, index) {
                final task = enrichedTasks[index];
                final assigneeName =
                    task['assignee_name'] as String? ?? 'Unassigned';
                final projectTitle =
                    task['project_title'] as String? ?? 'Unknown Project';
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
                              await Supabase.instance.client
                                  .from('tasks')
                                  .update({
                                    'status': value == true ? 'DONE' : 'TODO',
                                  })
                                  .eq('id', task['id']);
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
                                await Supabase.instance.client
                                    .from('tasks')
                                    .delete()
                                    .eq('id', task['id']);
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
                          final project = await SupabaseService.client
                              .from('projects')
                              .select()
                              .eq('id', task['project_id'])
                              .single();

                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ProjectDetailScreen(project: project),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Could not load project: $e'),
                              ),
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
      },
    );
  }

  Future<List<Map<String, dynamic>>> _enrichTasksWithRelations(
    List<Map<String, dynamic>> tasks,
  ) async {
    final enrichedTasks = <Map<String, dynamic>>[];

    for (final task in tasks) {
      final enrichedTask = Map<String, dynamic>.from(task);

      // Fetch assignee if exists
      if (task['assignee_id'] != null) {
        try {
          final assignee = await Supabase.instance.client
              .from('members')
              .select('name')
              .eq('id', task['assignee_id'])
              .maybeSingle();

          enrichedTask['assignee_name'] = assignee?['name'];
        } catch (e) {
          enrichedTask['assignee_name'] = 'Unknown';
        }
      }

      // Fetch project
      if (task['project_id'] != null) {
        try {
          final project = await Supabase.instance.client
              .from('projects')
              .select('title')
              .eq('id', task['project_id'])
              .maybeSingle();

          enrichedTask['project_title'] = project?['title'];
        } catch (e) {
          enrichedTask['project_title'] = 'Unknown Project';
        }
      }

      enrichedTasks.add(enrichedTask);
    }

    return enrichedTasks;
  }
}
