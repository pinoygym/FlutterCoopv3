import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';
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
            Tab(text: 'Tasks', icon: Icon(Icons.check_box)), // Placeholder for task board
            Tab(text: 'Proposals', icon: Icon(Icons.how_to_vote)), // Placeholder for proposals
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const ProjectListScreen(),
          // Global Task List - Reusing ProjectDetailScreen's task logic but for all tasks
          // For now, let's just make a simple global task list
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
    final database = Provider.of<AppDatabase>(context);
    return StreamBuilder<List<drift.TypedResult>>(
      stream: (database.select(database.tasks))
        .join([
          drift.leftOuterJoin(database.members, database.members.id.equalsExp(database.tasks.assigneeId)),
          drift.innerJoin(database.projects, database.projects.id.equalsExp(database.tasks.projectId)),
        ])
        .watch(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final rows = snapshot.data!;
        
        if (rows.isEmpty) return const Center(child: Text('No tasks found'));

        return ListView.builder(
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final row = rows[index];
            final task = row.readTable(database.tasks);
            final member = row.readTableOrNull(database.members);
            final project = row.readTable(database.projects);

            return ListTile(
              title: Text(task.title),
              subtitle: Text('${project.title} • ${member?.name ?? 'Unassigned'}'),
              trailing: Checkbox(value: task.status == 'DONE', onChanged: (v) {}),
            );
          },
        );
      },
    );
  }
}
