import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'project_list_screen.dart';
import 'proposal_list_screen.dart';

class CoopCenterScreen extends StatefulWidget {
  const CoopCenterScreen({super.key});

  @override
  State<CoopCenterScreen> createState() => _CoopCenterScreenState();
}

class _CoopCenterScreenState extends State<CoopCenterScreen> with SingleTickerProviderStateMixin {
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
              itemCount: enrichedTasks.length,
              itemBuilder: (context, index) {
                final task = enrichedTasks[index];
                final assigneeName = task['assignee_name'] as String? ?? 'Unassigned';
                final projectTitle = task['project_title'] as String? ?? 'Unknown Project';
                final status = task['status'] as String? ?? 'TODO';

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(task['title'] as String? ?? 'Untitled Task'),
                    subtitle: Text('$projectTitle • $assigneeName'),
                    trailing: Checkbox(
                      value: status == 'DONE',
                      onChanged: (value) async {
                        try {
                          await Supabase.instance.client
                              .from('tasks')
                              .update({'status': value == true ? 'DONE' : 'TODO'})
                              .eq('id', task['id']);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error updating task: $e')),
                            );
                          }
                        }
                      },
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<List<Map<String, dynamic>>> _enrichTasksWithRelations(List<Map<String, dynamic>> tasks) async {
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
