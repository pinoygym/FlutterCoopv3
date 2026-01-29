import 'package:flutter/material.dart';
import '../../database/supabase_service.dart';
import 'add_task_screen.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Map<String, dynamic> project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.project['title'] ?? 'Project')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddTaskScreen(projectId: widget.project['id']),
            ),
          );
          if (result == true && mounted) {
            setState(() {});
          }
        },
        child: const Icon(Icons.add_task),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              widget.project['description'] ?? '',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              'Tasks',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: SupabaseService.getTasksStream(widget.project['id']),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final tasks = snapshot.data ?? [];

                if (tasks.isEmpty) {
                  return const Center(child: Text('No tasks yet.'));
                }

                // Create a secondary stream for members to resolve assignee names
                return StreamBuilder<List<Map<String, dynamic>>>(
                  stream: SupabaseService.getMembersStream(),
                  builder: (context, membersSnapshot) {
                    final members = membersSnapshot.data ?? [];
                    final memberMap = {
                      for (var m in members) m['id']: m['name'],
                    };

                    return ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (itemContext, index) {
                        final task = tasks[index];
                        final assigneeId = task['assignee_id'];
                        final assigneeName = assigneeId != null
                            ? memberMap[assigneeId]
                            : null;

                        return ListTile(
                          title: Text(task['title'] ?? 'Untitled'),
                          subtitle: Text(
                            assigneeName != null
                                ? 'Assigned to: $assigneeName'
                                : 'Unassigned',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: task['status'] == 'DONE',
                                onChanged: (bool? value) async {
                                  final scaffoldMessenger =
                                      ScaffoldMessenger.of(context);
                                  final newStatus = value == true
                                      ? 'DONE'
                                      : 'TODO';
                                  try {
                                    await SupabaseService.updateTask(
                                      task['id'],
                                      {'status': newStatus},
                                    );
                                    // Force rebuild to show updated status immediately if stream lags
                                    if (mounted) setState(() {});
                                  } catch (e) {
                                    if (mounted) {
                                      scaffoldMessenger.showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Error updating task: $e',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.grey,
                                ),
                                onPressed: () async {
                                  final scaffoldMessenger =
                                      ScaffoldMessenger.of(context);
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text('Delete Task'),
                                      content: const Text('Are you sure?'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            false,
                                          ),
                                          child: const Text('Cancel'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            true,
                                          ),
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
                                      await SupabaseService.client
                                          .from('tasks')
                                          .delete()
                                          .eq('id', task['id']);
                                      if (mounted) {
                                        setState(() {});
                                        scaffoldMessenger.showSnackBar(
                                          const SnackBar(
                                            content: Text('Task deleted'),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        scaffoldMessenger.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Error deleting task: $e',
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
