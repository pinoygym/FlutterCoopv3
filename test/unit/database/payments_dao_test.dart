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

  group('Payments DAO Tests', () {
    late int memberId;
    late int productId;
    late int loanId;

    setUp(() async {
      // Create test data
      memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(),
      );

      loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          amount: 5000.0,
          status: 'ACTIVE',
        ),
      );
    });

    test('should create payment record', () async {
      final paymentId = await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 500.0),
      );

      final payment = await (db.select(db.payments)..where((p) => p.id.equals(paymentId))).getSingle();
      expect(payment.loanId, loanId);
      expect(payment.amount, 500.0);
      expect(payment.reference, isNotNull);
    });

    test('should create payment with custom reference', () async {
      final paymentId = await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 1000.0, reference: 'REF-12345'),
      );

      final payment = await (db.select(db.payments)..where((p) => p.id.equals(paymentId))).getSingle();
      expect(payment.reference, 'REF-12345');
    });

    test('should query payments by loan', () async {
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 500.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 300.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 200.0));

      final payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loanId))).get();
      expect(payments.length, 3);
      expect(payments.every((p) => p.loanId == loanId), true);
    });

    test('should calculate total payments for a loan', () async {
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 1000.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 1500.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 500.0));

      final payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loanId))).get();
      final total = payments.fold<double>(0, (sum, payment) => sum + payment.amount);
      expect(total, 3000.0);
    });

    test('should calculate payment summaries for reports', () async {
      // Create multiple loans and payments
      final loan2Id = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 3000.0),
      );

      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 1000.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 500.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan2Id, amount: 750.0));

      final allPayments = await db.select(db.payments).get();
      final totalCollected = allPayments.fold<double>(0, (sum, p) => sum + p.amount);
      expect(totalCollected, 2250.0);
    });

    test('should delete payment', () async {
      final paymentId = await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 500.0),
      );

      await (db.delete(db.payments)..where((p) => p.id.equals(paymentId))).go();

      final payments = await (db.select(db.payments)..where((p) => p.id.equals(paymentId))).get();
      expect(payments, isEmpty);
    });

    test('should track payment dates', () async {
      final paymentId = await db.into(db.payments).insert(
        TestFixtures.createPayment(loanId: loanId, amount: 500.0),
      );

      final payment = await (db.select(db.payments)..where((p) => p.id.equals(paymentId))).getSingle();
      expect(payment.date, isNotNull);
      expect(payment.createdAt, isNotNull);
    });

    test('should handle multiple payments for multiple loans', () async {
      final member2Id = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower 2'),
      );

      final loan2Id = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: member2Id, productId: productId, amount: 4000.0),
      );

      // Payments for loan 1
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 500.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 300.0));

      // Payments for loan 2
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loan2Id, amount: 1000.0));

      final loan1Payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loanId))).get();
      final loan2Payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loan2Id))).get();

      expect(loan1Payments.length, 2);
      expect(loan2Payments.length, 1);
    });

    test('should calculate remaining balance', () async {
      final loanAmount = 5000.0;
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 1000.0));
      await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 1500.0));

      final payments = await (db.select(db.payments)..where((p) => p.loanId.equals(loanId))).get();
      final totalPaid = payments.fold<double>(0, (sum, p) => sum + p.amount);
      final remaining = loanAmount - totalPaid;

      expect(remaining, 2500.0);
    });
  });
}
