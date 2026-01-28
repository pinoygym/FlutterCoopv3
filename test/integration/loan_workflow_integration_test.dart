import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:loan_management_system/main.dart';
import '../helpers/test_helpers.dart';
import '../helpers/test_fixtures.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = createTestDatabase();
  });

  tearDown(() async {
    await cleanupDatabase(db);
  });

  group('Loan Workflow Integration Tests', () {
    testWidgets('should complete full loan workflow', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await tester.pumpWidget(
        Provider<AppDatabase>.value(
          value: db,
          child: const LoanManagementApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Create Member
      await tester.tap(find.text('Manage Members'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Full Name *'), 'John Borrower');
      await tester.tap(find.text('Save Member'));
      await tester.pumpAndSettle();

      expect(find.text('John Borrower'), findsOneWidget);
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();

      // Step 2: Create Loan Product
      await tester.tap(find.text('Manage Loans'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Loan Products'));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Product Name'), 'Quick Loan');
      await tester.enterText(find.widgetWithText(TextFormField, 'Interest Rate (%)'), '12');
      await tester.enterText(find.widgetWithText(TextFormField, 'Duration (Days)'), '30');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      expect(find.text('Quick Loan'), findsOneWidget);
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();

      // Step 3: Create Loan Application
      await tester.tap(find.text('New Loan'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      // Select member
      await tester.tap(find.text('Select Member'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('John Borrower').last);
      await tester.pumpAndSettle();

      // Select loan product
      await tester.tap(find.text('Select Loan Type'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quick Loan (12.0%)').last);
      await tester.pumpAndSettle();

      // Enter amount
      await tester.enterText(find.widgetWithText(TextFormField, 'Loan Amount (PHP)'), '5000');
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.text('Submit Application'));
      await tester.pumpAndSettle();

      // Verify loan created
      expect(find.textContaining('5000.0'), findsOneWidget);
      expect(find.textContaining('PENDING'), findsOneWidget);

      // Verify in database
      final loans = await db.select(db.loans).get();
      expect(loans.length, 1);
      expect(loans.first.amount, 5000.0);
      expect(loans.first.status, 'PENDING');

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should approve and disburse loan', (WidgetTester tester) async {
      setupLargeScreen(tester);

      // Setup test data
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          amount: 3000.0,
          status: 'PENDING',
        ),
      );

      await tester.pumpWidget(
        Provider<AppDatabase>.value(
          value: db,
          child: const LoanManagementApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to loans
      await tester.tap(find.text('Manage Loans'));
      await tester.pumpAndSettle();

      // Open loan details
      await tester.tap(find.text('Borrower'));
      await tester.pumpAndSettle();

      // Approve loan
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      // Verify status updated
      var loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      expect(loan.status, 'APPROVED');

      // Disburse loan
      await tester.tap(find.text('Disburse'));
      await tester.pumpAndSettle();

      // Verify status updated to ACTIVE
      loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      expect(loan.status, 'ACTIVE');
      expect(loan.disbursedDate, isNotNull);
      expect(loan.dueDate, isNotNull);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should process payment', (WidgetTester tester) async {
      setupLargeScreen(tester);

      // Setup test data
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          amount: 5000.0,
          status: 'ACTIVE',
        ),
      );

      await tester.pumpWidget(
        Provider<AppDatabase>.value(
          value: db,
          child: const LoanManagementApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to loans
      await tester.tap(find.text('Manage Loans'));
      await tester.pumpAndSettle();

      // Open loan details
      await tester.tap(find.text('Borrower'));
      await tester.pumpAndSettle();

      // Make payment
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '1000');
      await tester.tap(find.text('Pay'));
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Verify payment recorded
      final payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loanId))).get();
      expect(payments.length, 1);
      expect(payments.first.amount, 1000.0);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should handle multiple payments', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          amount: 5000.0,
          status: 'ACTIVE',
        ),
      );

      // Make first payment directly
      await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 1000.0),
      );

      // Make second payment directly
      await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 1500.0),
      );

      // Verify total payments
      final payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loanId))).get();
      final totalPaid = payments.fold<double>(0, (sum, p) => sum + p.amount);
      expect(totalPaid, 2500.0);

      // Calculate remaining balance
      final loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      final remaining = loan.amount - totalPaid;
      expect(remaining, 2500.0);
    });
  });
}
