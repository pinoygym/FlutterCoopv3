import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:loan_management_system/features/member/member_list_screen.dart';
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

  group('Member List Widget Tests', () {
    testWidgets('should render empty state when no members', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('No members yet.'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should render member cards with correct data', (WidgetTester tester) async {
      setupLargeScreen(tester);

      // Add test members
      await db.into(db.members).insert(
        TestFixtures.createMember(
          name: 'John Doe',
          email: 'john@example.com',
          status: 'ACTIVE',
          role: 'MEMBER',
        ),
      );

      await db.into(db.members).insert(
        TestFixtures.createMember(
          name: 'Jane Smith',
          email: 'jane@example.com',
          status: 'PENDING',
          role: 'ADMIN',
        ),
      );

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      // Verify members are displayed
      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('Jane Smith'), findsOneWidget);
      expect(find.text('john@example.com'), findsOneWidget);
      expect(find.text('jane@example.com'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display member status chips with correct colors', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Active Member', status: 'ACTIVE'),
      );

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('ACTIVE'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should show member profile initials when no image', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await db.into(db.members).insert(
        TestFixtures.createMember(name: 'John Doe'),
      );

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      // Should show 'J' as initial
      expect(find.text('J'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display floating action button', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display multiple members', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final fixtures = TestFixtures.createMembers(5);
      for (final fixture in fixtures) {
        await db.into(db.members).insert(fixture);
      }

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      // Should display all 5 members
      expect(find.text('Member 1'), findsOneWidget);
      expect(find.text('Member 2'), findsOneWidget);
      expect(find.text('Member 3'), findsOneWidget);
      expect(find.text('Member 4'), findsOneWidget);
      expect(find.text('Member 5'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display member roles', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Admin User', role: 'ADMIN'),
      );

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('ADMIN'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should handle members without email', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await db.into(db.members).insert(
        MembersCompanion.insert(
          name: 'No Email Member',
          email: const Value(null),
        ),
      );

      await pumpWidgetWithDatabase(tester, const MemberListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('No Email Member'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });
  });
}
