// ignore_for_file: avoid_print
// Proof Script: Member Save Functionality Test
// This script demonstrates the member save functionality improvements
//
// To run this script:
// 1. Ensure you have a .env file with valid Supabase credentials
// 2. Run: flutter run test/proof_script_member_save.dart
//
// This script will:
// - Initialize Supabase
// - Attempt to insert a test member
// - Verify the member was created
// - Update the member
// - Verify the update
// - Clean up test data

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Mock SharedPreferences for testing environment
  SharedPreferences.setMockInitialValues({});

  print('=== Member Save Functionality Test ===\n');

  try {
    // Load environment variables
    print('1. Loading environment variables...');
    await dotenv.load(fileName: '.env');
    print('   ✓ Environment loaded\n');

    // Initialize Supabase
    print('2. Initializing Supabase...');
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    final client = Supabase.instance.client;
    print('   ✓ Supabase initialized\n');

    // Test 1: Insert new member
    print('3. Testing INSERT operation...');
    final testMember = {
      'name': 'Test User ${DateTime.now().millisecondsSinceEpoch}',
      'email': 'test@example.com',
      'phone': '123-456-7890',
      'role': 'MEMBER',
      'status': 'PENDING',
      'bio': 'This is a test member created by proof script',
    };

    print('   Data to insert: $testMember');
    final insertResponse = await client
        .from('members')
        .insert(testMember)
        .select();

    if (insertResponse.isEmpty) {
      throw Exception('Insert failed: No data returned');
    }

    final insertedMember = insertResponse[0];
    final memberId = insertedMember['id'];
    print('   ✓ Member inserted successfully');
    print('   Member ID: $memberId');
    print('   Response: $insertedMember\n');

    // Test 2: Update member
    print('4. Testing UPDATE operation...');
    final updateData = {
      'name': 'Updated Test User',
      'status': 'ACTIVE',
      'bio': 'This member was updated by proof script',
    };

    print('   Data to update: $updateData');
    final updateResponse = await client
        .from('members')
        .update(updateData)
        .eq('id', memberId)
        .select();

    if (updateResponse.isEmpty) {
      throw Exception('Update failed: No data returned');
    }

    final updatedMember = updateResponse[0];
    print('   ✓ Member updated successfully');
    print('   Response: $updatedMember\n');

    // Test 3: Verify update
    print('5. Verifying update...');
    if (updatedMember['name'] != 'Updated Test User') {
      throw Exception('Name was not updated correctly');
    }
    if (updatedMember['status'] != 'ACTIVE') {
      throw Exception('Status was not updated correctly');
    }
    print('   ✓ Update verified\n');

    // Cleanup
    print('6. Cleaning up test data...');
    await client.from('members').delete().eq('id', memberId);
    print('   ✓ Test member deleted\n');

    print('=== ALL TESTS PASSED ===');
    print('\nThe member save functionality is working correctly!');
    print('You can now use the app to add and edit members.\n');
  } on PostgrestException catch (e) {
    print('\n❌ Database Error:');
    print('   Message: ${e.message}');
    print('   Details: ${e.details}');
    print('   Hint: ${e.hint}');
    print('   Code: ${e.code}');
    print('\nPossible causes:');
    print('- The members table does not exist (run supabase_schema.sql)');
    print('- Invalid Supabase credentials in .env file');
    print('- Network connectivity issues');
  } catch (e, stackTrace) {
    print('\n❌ Error: $e');
    print('Stack trace: $stackTrace');
    print('\nPossible causes:');
    print('- Missing .env file (copy from .env.example)');
    print('- Invalid Supabase URL or anon key');
    print('- Network connectivity issues');
  }
}
