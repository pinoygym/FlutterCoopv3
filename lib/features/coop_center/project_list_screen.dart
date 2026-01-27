import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';
import 'add_project_screen.dart';
import 'project_detail_screen.dart';

class ProjectListScreen extends StatelessWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProjectScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<Project>>(
        stream: database.select(database.projects).watch(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
             return Center(child: Text('Error: ${snapshot.error}'));
          }

          final projects = snapshot.data ?? [];
          
          if (projects.isEmpty) {
            return const Center(child: Text('No projects yet.'));
          }

          return ListView.builder(
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return Card(
                child: ListTile(
                  title: Text(project.title),
                  subtitle: Text(project.description),
                  trailing: Text('${project.progress}%'),
                  onTap: () {
                     Navigator.push(
                       context,
                       MaterialPageRoute(builder: (context) => ProjectDetailScreen(project: project)),
                     );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
