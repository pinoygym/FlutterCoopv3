import 'package:flutter/material.dart';
import '../../database/supabase_service.dart';

class AddProposalScreen extends StatefulWidget {
  const AddProposalScreen({super.key});

  @override
  State<AddProposalScreen> createState() => _AddProposalScreenState();
}

class _AddProposalScreenState extends State<AddProposalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  Map<String, dynamic>? _author;

  Future<void> _save() async {
    if (_formKey.currentState!.validate() && _author != null) {
      try {
        await SupabaseService.createProposal({
          'title': _titleController.text,
          'description': _descController.text,
          'author_id': _author!['id'],
        });
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('$e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 5,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: SupabaseService.getMembersStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return DropdownButtonFormField<Map<String, dynamic>>(
                    // value is deprecated for form fields, use initialValue or rely on controller/onChanged
                    value: _author,
                    items: snapshot.data!
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(m['name'] ?? 'Unknown'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _author = v),
                    decoration: const InputDecoration(
                      labelText: 'Author',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null ? 'Required' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Submit Proposal'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
