import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  final int projectId;
  const AddTaskScreen({super.key, required this.projectId});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  Map<String, dynamic>? _assignee;

  Future<void> _saveTask() async {
    if (_formKey.currentState!.validate()) {
      try {
        final repository = ref.read(projectRepositoryProvider);
        await repository.createTask({
          'project_id': widget.projectId,
          'title': _titleController.text,
          'assignee_id': _assignee?['id'],
          'status': 'TODO',
          'points': 10,
        });

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Task added!')));
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: ref
                    .read(memberRepositoryProvider)
                    .getMembers(limit: 100),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }

                  if (snapshot.hasError) {
                    return Text('Error loading members: ${snapshot.error}');
                  }

                  final members = snapshot.data ?? [];

                  return DropdownButtonFormField<int>(
                    key: ValueKey(
                      'assignee_${members.length}_${_assignee?['id']}',
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Assignee (Optional)',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _assignee?['id'],
                    items: members
                        .map(
                          (m) => DropdownMenuItem<int>(
                            value: m['id'] as int,
                            child: Text(m['name'] ?? 'Unknown'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _assignee = members.firstWhere((m) => m['id'] == v);
                      });
                    },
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
