import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';

class AddTaskScreen extends StatefulWidget {
  final int projectId;
  const AddTaskScreen({super.key, required this.projectId});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  Member? _assignee;

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      final database = Provider.of<AppDatabase>(context, listen: false);
      
      try {
        await database.into(database.tasks).insert(
          TasksCompanion(
            projectId: drift.Value(widget.projectId),
            title: drift.Value(_titleController.text),
            assigneeId: drift.Value(_assignee?.id),
            status: const drift.Value('TODO'),
            points: const drift.Value(10), // Default points
          ),
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task added!')));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Task')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Task Title', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Member>>(
                stream: database.select(database.members).watch(),
                builder: (context, snapshot) {
                   if (!snapshot.hasData) return const CircularProgressIndicator();
                   return DropdownButtonFormField<Member>(
                    decoration: const InputDecoration(labelText: 'Assignee (Optional)', border: OutlineInputBorder()),
                    value: _assignee,
                    items: snapshot.data!.map((m) => DropdownMenuItem(
                      value: m,
                      child: Text(m.name),
                    )).toList(),
                    onChanged: (v) => setState(() => _assignee = v),
                   );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveTask,
                child: const Text('Create Task'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
