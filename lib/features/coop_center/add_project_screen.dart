import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';

class AddProjectScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? project;
  const AddProjectScreen({super.key, this.project});

  @override
  ConsumerState<AddProjectScreen> createState() => _AddProjectScreenState();
}

class _AddProjectScreenState extends ConsumerState<AddProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  Map<String, dynamic>? _selectedLeader;
  String _selectedStatus = 'PLANNED';

  @override
  void initState() {
    super.initState();
    if (widget.project != null) {
      _titleController.text = widget.project!['title'] ?? '';
      _descriptionController.text = widget.project!['description'] ?? '';
      _selectedStatus = widget.project!['status'] ?? 'PLANNED';
      // Leader will be handled by setting initial value if we have the ID
    }
  }

  Future<void> _saveProject() async {
    if (_formKey.currentState!.validate() && _selectedLeader != null) {
      try {
        final data = {
          'title': _titleController.text,
          'description': _descriptionController.text,
          'leader_id': _selectedLeader!['id'],
          'status': _selectedStatus,
        };

        final repository = ref.read(projectRepositoryProvider);
        if (widget.project != null) {
          await repository.updateProject(widget.project!['id'], data);
        } else {
          await repository.createProject(data);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.project != null
                    ? 'Project updated!'
                    : 'Project created!',
              ),
            ),
          );
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project != null ? 'Edit Project' : 'New Project'),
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
                  labelText: 'Project Title',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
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

                  // Handle auto-selecting leader when editing
                  if (widget.project != null && _selectedLeader == null) {
                    final rawLeaderId = widget.project!['leader_id'];
                    // Handle case where leader_id might be the ID or the joined object
                    final leaderId = rawLeaderId is Map
                        ? rawLeaderId['id']
                        : rawLeaderId;

                    if (leaderId != null) {
                      try {
                        _selectedLeader = members.firstWhere(
                          (m) =>
                              (m['id'] as num).toInt() ==
                              (leaderId as num).toInt(),
                        );
                      } catch (e) {
                        // Leader not found in current members list
                      }
                    }
                  }

                  return DropdownButtonFormField<int>(
                    key: ValueKey(
                      'leader_${members.length}_${_selectedLeader?['id']}',
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Project Leader',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedLeader != null
                        ? (_selectedLeader!['id'] as num).toInt()
                        : null,
                    items: members
                        .map(
                          (m) => DropdownMenuItem<int>(
                            value: (m['id'] as num).toInt(),
                            child: Text(m['name'] ?? 'Unknown'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedLeader = members.firstWhere(
                          (m) => (m['id'] as num).toInt() == v,
                        );
                      });
                    },
                    validator: (v) => v == null ? 'Required' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                initialValue: _selectedStatus,
                items: ['PLANNED', 'ACTIVE', 'ON_HOLD', 'COMPLETED']
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _selectedStatus = v!),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveProject,
                child: Text(
                  widget.project != null ? 'Update Project' : 'Create Project',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
