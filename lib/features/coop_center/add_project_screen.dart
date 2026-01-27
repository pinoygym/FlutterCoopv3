import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';

class AddProjectScreen extends StatefulWidget {
  const AddProjectScreen({super.key});

  @override
  State<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends State<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  
  Member? _selectedLeader;

  Future<void> _saveProject() async {
    if (_formKey.currentState!.validate() && _selectedLeader != null) {
      final database = Provider.of<AppDatabase>(context, listen: false);
      
      try {
        await database.into(database.projects).insert(
          ProjectsCompanion(
            title: drift.Value(_titleController.text),
            description: drift.Value(_descriptionController.text),
            leaderId: drift.Value(_selectedLeader!.id),
            status: const drift.Value('PLANNED'),
          ),
        );
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Project created!')));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New Project')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Project Title', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Member>>(
                stream: database.select(database.members).watch(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  return DropdownButtonFormField<Member>(
                    decoration: const InputDecoration(labelText: 'Project Leader', border: OutlineInputBorder()),
                    value: _selectedLeader,
                    items: snapshot.data!.map((m) => DropdownMenuItem(
                      value: m,
                      child: Text(m.name),
                    )).toList(),
                    onChanged: (v) => setState(() => _selectedLeader = v),
                  );
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveProject,
                child: const Text('Create Project'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
