import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:loan_management_system/features/loan/loan_list_screen.dart';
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

  group('Loan List Widget Tests', () {
    testWidgets('should render empty state when no loans', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('No active loans.'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should render loan cards with member names and amounts', (WidgetTester tester) async {
      setupLargeScreen(tester);

      // Create test data
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'John Doe'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          amount: 5000.0,
          status: 'PENDING',
        ),
      );

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('PHP 5000.0 - PENDING'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display loan status correctly', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Jane Smith'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          amount: 3000.0,
          status: 'ACTIVE',
        ),
      );

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('PHP 3000.0 - ACTIVE'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display settings button for loan products', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.settings), findsOneWidget);
      expect(find.byTooltip('Loan Products'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display new loan button', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.text('New Loan'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display multiple loans', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final member1Id = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Member 1'),
      );

      final member2Id = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Member 2'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: member1Id, productId: productId, amount: 1000.0),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: member2Id, productId: productId, amount: 2000.0),
      );

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('Member 1'), findsOneWidget);
      expect(find.text('Member 2'), findsOneWidget);
      expect(find.text('PHP 1000.0 - PENDING'), findsOneWidget);
      expect(find.text('PHP 2000.0 - PENDING'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display chevron icon for navigation', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Test Member'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId),
      );

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.chevron_right), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should handle different loan statuses', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 1000.0, status: 'PENDING'),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 2000.0, status: 'ACTIVE'),
      );

      await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 3000.0, status: 'PAID'),
      );

      await pumpWidgetWithDatabase(tester, const LoanListScreen(), db);
      await tester.pumpAndSettle();

      expect(find.textContaining('PENDING'), findsOneWidget);
      expect(find.textContaining('ACTIVE'), findsOneWidget);
      expect(find.textContaining('PAID'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });
  });
}
