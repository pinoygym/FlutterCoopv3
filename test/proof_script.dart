import 'dart:io';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:drift/drift.dart';

void main() async {
  print('--- PROOF SCRIPT START ---');
  
  final envFile = File('.env');
  if (envFile.existsSync()) {
    dotenv.testLoad(fileInput: envFile.readAsStringSync());
    print('Loaded .env');
  } else {
    print('Error: .env file not found');
    return;
  }

  try {
    final db = AppDatabase();
    print('Database connected.');

    // Fetch all members
    print('\nFetching Members...');
    final members = await db.select(db.members).get();
    
    if (members.isEmpty) {
      print('No members found in the database. (Did you run the full_flow_test that inserts data?)');
      // Note: testing usually uses in-memory or rolls back. 
      // db_connectivity_test SHOULD have inserted one if it wasn't transactional rollback.
      // Let's insert one just to be sure if verifying "NOW".
      
       print('Inserting a proof member...');
       await db.into(db.members).insert(
        MembersCompanion(
          name: const Value('Proof User'),
          email: const Value('proof@local.db'),
          status: const Value('ACTIVE'),
        )
      );
      print('Proof member inserted.');
      
      final newMembers = await db.select(db.members).get();
      for (var m in newMembers) {
        print('  - Member: ID=${m.id}, Name=${m.name}, Email=${m.email}, Status=${m.status}');
      }
      
    } else {
      for (var m in members) {
        print('  - Member: ID=${m.id}, Name=${m.name}, Email=${m.email}, Status=${m.status}');
      }
    }
    
    await db.close();
    print('\n--- PROOF SCRIPT FINISHED ---');
  } catch (e) {
    print('Error executing proof script: $e');
  }
}
