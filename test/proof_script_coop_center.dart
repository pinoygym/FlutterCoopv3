// ignore_for_file: avoid_print
// Proof Script: Coop Center Functionality Test
// This script demonstrates the coordination center functionality
//
// To run this script:
// 1. Ensure you have a .env file with valid Supabase credentials
// 2. Run: flutter run test/proof_script_coop_center.dart
//
// This script will:
// - Initialize Supabase
// - Create a test member (to be leader/author)
// - Create a Project
// - Create a Task
// - Create a Proposal
// - Update Task status
// - Delete Task, Proposal, Project
// - Cleanup

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  print('=== Coop Center Functionality Test ===\n');

  try {
    print('1. Loading environment variables...');
    await dotenv.load(fileName: '.env');
    print('   ✓ Environment loaded\n');

    print('2. Initializing Supabase...');
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    final client = Supabase.instance.client;
    print('   ✓ Supabase initialized\n');

    // 1. Create Test Member
    print('3. Creating test member (leader)...');
    int? memberId;
    try {
      final testMember = {
        'name': 'Test Leader ${DateTime.now().millisecondsSinceEpoch}',
        'email': 'leader_${DateTime.now().millisecondsSinceEpoch}@test.com',
        'role': 'MEMBER',
        'status': 'ACTIVE',
      };
      final memberRes = await client
          .from('members')
          .insert(testMember)
          .select()
          .single();
      memberId = memberRes['id'] as int;
      print('   ✓ Member created: $memberId\n');
    } catch (e) {
      print('   ❌ Error creating member: $e');
      return;
    }

    if (memberId == null) {
      print('   ❌ memberId is null, stopping.');
      return;
    }

    // 2. Create Project
    print('4. Creating Project...');
    int? projectId;
    try {
      final projectData = {
        'title': 'Test Project ${DateTime.now().millisecondsSinceEpoch}',
        'description': 'Description for test project',
        'leader_id': memberId,
        'status': 'PLANNED',
      };
      final projectRes = await client
          .from('projects')
          .insert(projectData)
          .select()
          .single();
      projectId = projectRes['id'] as int;
      print('   ✓ Project created: $projectId\n');
    } catch (e) {
      print('   ❌ Error creating project: $e');
    }

    // 3. Create Task
    print('5. Creating Task...');
    int? taskId;
    if (projectId != null) {
      try {
        final taskData = {
          'project_id': projectId,
          'title': 'Test Task',
          'status': 'TODO',
          'assignee_id': memberId,
        };
        final taskRes = await client
            .from('tasks')
            .insert(taskData)
            .select()
            .single();
        taskId = taskRes['id'] as int;
        print('   ✓ Task created: $taskId\n');
      } catch (e) {
        print('   ❌ Error creating task: $e');
      }
    }

    // 4. Update Task
    print('6. Updating Task...');
    if (taskId != null) {
      try {
        final updateTaskRes = await client
            .from('tasks')
            .update({'status': 'DONE'})
            .eq('id', taskId)
            .select()
            .single();
        if (updateTaskRes['status'] != 'DONE')
          throw Exception('Task update failed');
        print('   ✓ Task updated to DONE\n');
      } catch (e) {
        print('   ❌ Error updating task: $e');
      }
    }

    // 5. Create Proposal
    print('7. Creating Proposal...');
    int? proposalId;
    try {
      final proposalData = {
        'title': 'Test Proposal',
        'description': 'Proposal description',
        'author_id': memberId,
        'votes_for': 0,
        'votes_against': 0,
      };
      final proposalRes = await client
          .from('proposals')
          .insert(proposalData)
          .select()
          .single();
      proposalId = proposalRes['id'] as int;
      print('   ✓ Proposal created: $proposalId\n');
    } catch (e) {
      print('   ❌ Error creating proposal: $e');
    }

    // 6. Delete Task
    print('8. Deleting Task...');
    if (taskId != null) {
      try {
        await client.from('tasks').delete().eq('id', taskId);
        final checkTask = await client
            .from('tasks')
            .select()
            .eq('id', taskId)
            .maybeSingle();
        if (checkTask != null) throw Exception('Task deletion failed');
        print('   ✓ Task deleted\n');
      } catch (e) {
        print('   ❌ Error deleting task: $e');
      }
    }

    // 7. Delete Proposal
    if (proposalId != null) {
      print('9. Deleting Proposal...');
      try {
        await client.from('proposals').delete().eq('id', proposalId);
        final checkProposal = await client
            .from('proposals')
            .select()
            .eq('id', proposalId)
            .maybeSingle();
        if (checkProposal != null) throw Exception('Proposal deletion failed');
        print('   ✓ Proposal deleted\n');
      } catch (e) {
        print('   ❌ Error deleting proposal: $e');
      }
    }

    // 8. Delete Project
    if (projectId != null) {
      print('10. Deleting Project...');
      try {
        await client.from('projects').delete().eq('id', projectId);
        final checkProject = await client
            .from('projects')
            .select()
            .eq('id', projectId)
            .maybeSingle();
        if (checkProject != null) throw Exception('Project deletion failed');
        print('   ✓ Project deleted\n');
      } catch (e) {
        print('   ❌ Error deleting project: $e');
      }
    }

    // Cleanup Member
    print('11. Cleaning up member...');
    try {
      await client.from('members').delete().eq('id', memberId);
      print('   ✓ Test member deleted\n');
    } catch (e) {
      print('   ❌ Error deleting member: $e');
    }

    print('=== TEST COMPLETE ===');
  } catch (e, stack) {
    print('\n❌ Critical Error: $e');
    print('Stack: $stack');
  }
}
