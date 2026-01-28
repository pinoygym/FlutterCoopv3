import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/database/schema.dart';
import '../../helpers/test_helpers.dart';
import '../../helpers/test_fixtures.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = createTestDatabase();
  });

  tearDown(() async {
    await cleanupDatabase(db);
  });

  group('Members DAO Tests', () {
    test('should create a member with all fields', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(
          name: 'John Doe',
          email: 'john@example.com',
          phone: '09171234567',
          role: 'MEMBER',
          status: 'ACTIVE',
        ),
      );

      expect(memberId, greaterThan(0));

      final member = await (db.select(db.members)..where((m) => m.id.equals(memberId))).getSingle();
      expect(member.name, 'John Doe');
      expect(member.email, 'john@example.com');
      expect(member.phone, '09171234567');
      expect(member.role, 'MEMBER');
      expect(member.status, 'ACTIVE');
    });

    test('should read member by ID', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Jane Smith'),
      );

      final member = await (db.select(db.members)..where((m) => m.id.equals(memberId))).getSingle();
      expect(member.id, memberId);
      expect(member.name, 'Jane Smith');
    });

    test('should update member fields', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Old Name', status: 'PENDING'),
      );

      await (db.update(db.members)..where((m) => m.id.equals(memberId))).write(
        MembersCompanion(
          name: const Value('New Name'),
          status: const Value('ACTIVE'),
        ),
      );

      final member = await (db.select(db.members)..where((m) => m.id.equals(memberId))).getSingle();
      expect(member.name, 'New Name');
      expect(member.status, 'ACTIVE');
    });

    test('should delete member', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'To Delete'),
      );

      await (db.delete(db.members)..where((m) => m.id.equals(memberId))).go();

      final members = await (db.select(db.members)..where((m) => m.id.equals(memberId))).get();
      expect(members, isEmpty);
    });

    test('should query members by status', () async {
      await db.into(db.members).insert(TestFixtures.createMember(name: 'Active 1', status: 'ACTIVE'));
      await db.into(db.members).insert(TestFixtures.createMember(name: 'Active 2', status: 'ACTIVE'));
      await db.into(db.members).insert(TestFixtures.createMember(name: 'Pending 1', status: 'PENDING'));

      final activeMembers = await (db.select(db.members)..where((m) => m.status.equals('ACTIVE'))).get();
      expect(activeMembers.length, 2);
      expect(activeMembers.every((m) => m.status == 'ACTIVE'), true);
    });

    test('should query members by role', () async {
      await db.into(db.members).insert(TestFixtures.createMember(name: 'Admin 1', role: 'ADMIN'));
      await db.into(db.members).insert(TestFixtures.createMember(name: 'Member 1', role: 'MEMBER'));
      await db.into(db.members).insert(TestFixtures.createMember(name: 'Member 2', role: 'MEMBER'));

      final memberRole = await (db.select(db.members)..where((m) => m.role.equals('MEMBER'))).get();
      expect(memberRole.length, 2);
      expect(memberRole.every((m) => m.role == 'MEMBER'), true);
    });

    test('should update wallet balance', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(walletBalance: 1000.0),
      );

      await (db.update(db.members)..where((m) => m.id.equals(memberId))).write(
        const MembersCompanion(walletBalance: Value(1500.0)),
      );

      final member = await (db.select(db.members)..where((m) => m.id.equals(memberId))).getSingle();
      expect(member.walletBalance, 1500.0);
    });

    test('should handle nullable fields correctly', () async {
      final memberId = await db.into(db.members).insert(
        MembersCompanion.insert(
          name: 'Minimal Member',
          email: const Value(null),
          phone: const Value(null),
        ),
      );

      final member = await (db.select(db.members)..where((m) => m.id.equals(memberId))).getSingle();
      expect(member.email, isNull);
      expect(member.phone, isNull);
      expect(member.name, 'Minimal Member');
    });

    test('should create multiple members', () async {
      final fixtures = TestFixtures.createMembers(5);
      for (final fixture in fixtures) {
        await db.into(db.members).insert(fixture);
      }

      final allMembers = await db.select(db.members).get();
      expect(allMembers.length, 5);
    });

    test('should maintain default values', () async {
      final memberId = await db.into(db.members).insert(
        MembersCompanion.insert(name: 'Default Test'),
      );

      final member = await (db.select(db.members)..where((m) => m.id.equals(memberId))).getSingle();
      expect(member.role, 'MEMBER'); // Default role
      expect(member.status, 'PENDING'); // Default status
      expect(member.walletBalance, 0.0); // Default balance
      expect(member.shareCapital, 0.0); // Default share capital
      expect(member.savingsBalance, 0.0); // Default savings
    });
  });
}
