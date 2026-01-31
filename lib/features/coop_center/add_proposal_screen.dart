import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';

class AddProposalScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? proposal;
  const AddProposalScreen({super.key, this.proposal});

  @override
  ConsumerState<AddProposalScreen> createState() => _AddProposalScreenState();
}

class _AddProposalScreenState extends ConsumerState<AddProposalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  Map<String, dynamic>? _author;

  @override
  void initState() {
    super.initState();
    if (widget.proposal != null) {
      _titleController.text = widget.proposal!['title'] ?? '';
      _descController.text = widget.proposal!['description'] ?? '';
    }
  }

  Future<void> _save() async {
    if (_formKey.currentState!.validate() && _author != null) {
      try {
        final data = {
          'title': _titleController.text,
          'description': _descController.text,
          'author_id': _author!['id'],
        };

        final repository = ref.read(projectRepositoryProvider);
        if (widget.proposal != null) {
          await repository.updateProposal(widget.proposal!['id'], data);
        } else {
          await repository.createProposal(data);
        }

        if (mounted) {
          Navigator.pop(context, true);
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
      appBar: AppBar(
        title: Text(widget.proposal != null ? 'Edit Proposal' : 'New Proposal'),
      ),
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

                  if (widget.proposal != null && _author == null) {
                    final authorId = widget.proposal!['author_id'];
                    try {
                      _author = members.firstWhere((m) => m['id'] == authorId);
                    } catch (e) {
                      // Author not found
                    }
                  }

                  return DropdownButtonFormField<int>(
                    key: ValueKey('author_${members.length}_${_author?['id']}'),
                    initialValue: _author?['id'],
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
                        _author = members.firstWhere((m) => m['id'] == v);
                      });
                    },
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
                child: Text(
                  widget.proposal != null
                      ? 'Update Proposal'
                      : 'Submit Proposal',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
