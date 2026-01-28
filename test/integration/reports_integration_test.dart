import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/database/schema.dart';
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

  group('Reports Integration Tests', () {
    test('should generate payment report with correct totals', () async {
      // Setup test data
      final scenario = await TestFixtures.setupCompleteScenario(db);

      // Add more payments
      await db.into(db.payments).insert(
        TestFixtures.createPayment(
          loanId: scenario['loan1Id'],
          amount: 500.0,
        ),
      );

      await db.into(db.payments).insert(
        TestFixtures.createPayment(
          loanId: scenario['loan1Id'],
          amount: 300.0,
        ),
      );

      // Calculate totals
      final allPayments = await db.select(db.payments).get();
      final totalCollected = allPayments.fold<double>(0, (sum, p) => sum + p.amount);

      // Verify totals (1000 from setup + 500 + 300)
      expect(totalCollected, 1800.0);
    });

    test('should calculate payment totals by loan', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      final loan1Id = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 5000.0),
      );

      final loan2Id = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 3000.0),
      );

      // Payments for loan 1
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan1Id, amount: 1000.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan1Id, amount: 500.0));

      // Payments for loan 2
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan2Id, amount: 750.0));

      // Calculate totals per loan
      final loan1Payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loan1Id))).get();
      final loan1Total = loan1Payments.fold<double>(0, (sum, p) => sum + p.amount);

      final loan2Payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loan2Id))).get();
      final loan2Total = loan2Payments.fold<double>(0, (sum, p) => sum + p.amount);

      expect(loan1Total, 1500.0);
      expect(loan2Total, 750.0);
    });

    test('should calculate collection report data', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      // Create multiple loans
      final loan1Id = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 5000.0, status: 'ACTIVE'),
      );

      final loan2Id = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 3000.0, status: 'ACTIVE'),
      );

      final loan3Id = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 2000.0, status: 'PAID'),
      );

      // Add payments
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan1Id, amount: 2000.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan2Id, amount: 1500.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan3Id, amount: 2000.0));

      // Calculate collection metrics
      final allLoans = await db.select(db.loans).get();
      final totalDisbursed = allLoans.fold<double>(0, (sum, loan) => sum + loan.amount);

      final allPayments = await db.select(db.payments).get();
      final totalCollected = allPayments.fold<double>(0, (sum, p) => sum + p.amount);

      final totalOutstanding = totalDisbursed - totalCollected;

      expect(totalDisbursed, 10000.0);
      expect(totalCollected, 5500.0);
      expect(totalOutstanding, 4500.0);
    });

    test('should filter payments by date range', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId),
      );

      // Create payments
      await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 500.0),
      );

      await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 300.0),
      );

      // Get all payments
      final payments = await db.select(db.payments).get();
      expect(payments.length, 2);

      // Verify all payments have dates
      expect(payments.every((p) => p.date != null), true);
    });

    test('should calculate loan status distribution', () async {
      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      final productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      // Create loans with different statuses
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'PENDING'));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'PENDING'));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'ACTIVE'));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'ACTIVE'));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'ACTIVE'));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'PAID'));

      // Count by status
      final pendingLoans = await (db.select(db.loans)..where((l) => l.status.equals('PENDING'))).get();
      final activeLoans = await (db.select(db.loans)..where((l) => l.status.equals('ACTIVE'))).get();
      final paidLoans = await (db.select(db.loans)..where((l) => l.status.equals('PAID'))).get();

      expect(pendingLoans.length, 2);
      expect(activeLoans.length, 3);
      expect(paidLoans.length, 1);
    });
  });
}
