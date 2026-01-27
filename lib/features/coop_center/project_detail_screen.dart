import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';
import 'add_task_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  final Project project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: Text(project.title)),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddTaskScreen(projectId: project.id)),
          );
        },
        child: const Icon(Icons.add_task),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(project.description, style: Theme.of(context).textTheme.bodyLarge),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text('Tasks', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: StreamBuilder<List<drift.TypedResult>>(
              stream: (database.select(database.tasks)..where((t) => t.projectId.equals(project.id)))
                .join([
                  drift.leftOuterJoin(database.members, database.members.id.equalsExp(database.tasks.assigneeId))
                ])
                .watch(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final rows = snapshot.data ?? [];
                
                if (rows.isEmpty) {
                  return const Center(child: Text('No tasks yet.'));
                }

                return ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    final task = row.readTable(database.tasks);
                    final assignee = row.readTableOrNull(database.members);

                    return ListTile(
                      title: Text(task.title),
                      subtitle: Text(assignee != null ? 'Assigned to: ${assignee.name}' : 'Unassigned'),
                      trailing: Checkbox(
                        value: task.status == 'DONE', 
                        onChanged: (bool? value) {
                          // Update task status (TODO implementation)
                        }
                      ),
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
