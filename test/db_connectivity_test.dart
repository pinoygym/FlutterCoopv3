import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:drift/drift.dart';

void main() async {
  final envFile = File('.env');
  if (envFile.existsSync()) {
    dotenv.testLoad(fileInput: envFile.readAsStringSync());
  }
  
  test('Neon DB Connection Verification', () async {
    final db = AppDatabase();
    
    // Create dummy member
    final id = await db.into(db.members).insert(
      MembersCompanion(
        name: const Value('TestUser'),
        email: const Value('test@neon.db'),
      ),
    );
    
    // Verify insertion
    final result = await (db.select(db.members)..where((tbl) => tbl.id.equals(id))).getSingle();
    
    expect(result.name, 'TestUser');
    print('Successfully connected to Neon DB and verified data persistence (Member ID: $id)');
    
    await db.close();
  }, timeout: const Timeout(Duration(seconds: 120)), skip: 'Requires live Neon DB connection');
}
