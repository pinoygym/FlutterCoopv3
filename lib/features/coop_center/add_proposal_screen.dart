import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';

class AddProposalScreen extends StatefulWidget {
  const AddProposalScreen({super.key});

  @override
  State<AddProposalScreen> createState() => _AddProposalScreenState();
}

class _AddProposalScreenState extends State<AddProposalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  Member? _author;

  Future<void> _save() async {
    if (_formKey.currentState!.validate() && _author != null) {
      final database = Provider.of<AppDatabase>(context, listen: false);
      
      try {
        await database.into(database.proposals).insert(
          ProposalsCompanion(
            title: drift.Value(_titleController.text),
            description: drift.Value(_descController.text),
            authorId: drift.Value(_author!.id),
          ),
        );
        if (mounted) {
           Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New Proposal')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
               TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
               TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                maxLines: 5,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Member>>(
                stream: database.select(database.members).watch(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  return DropdownButtonFormField<Member>(
                    value: _author,
                    items: snapshot.data!.map((m) => DropdownMenuItem(value: m, child: Text(m.name))).toList(),
                    onChanged: (v) => setState(() => _author = v),
                    decoration: const InputDecoration(labelText: 'Author', border: OutlineInputBorder()),
                  );
                }
              ),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _save, child: const Text('Submit Proposal')),
            ],
          ),
        ),
      ),
    );
  }
}
