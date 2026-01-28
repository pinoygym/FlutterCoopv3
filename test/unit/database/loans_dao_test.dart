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

  group('Loans and LoanProducts DAO Tests', () {
    late int memberId;
    late int productId;

    setUp(() async {
      // Create a member for loan tests
      memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower'),
      );

      // Create a loan product
      productId = await db.into(db.loanProducts).insert(
        TestFixtures.createLoanProduct(name: 'Personal Loan', interestRate: 10.0),
      );
    });

    test('should create loan product', () async {
      final product = await (db.select(db.loanProducts)..where((p) => p.id.equals(productId))).getSingle();
      expect(product.name, 'Personal Loan');
      expect(product.interestRate, 10.0);
      expect(product.durationDays, 30);
    });

    test('should create multiple loan products', () async {
      final products = TestFixtures.createLoanProducts();
      for (final product in products) {
        await db.into(db.loanProducts).insert(product);
      }

      final allProducts = await db.select(db.loanProducts).get();
      expect(allProducts.length, greaterThanOrEqualTo(3));
    });

    test('should create loan application', () async {
      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          amount: 5000.0,
          status: 'PENDING',
        ),
      );

      final loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      expect(loan.memberId, memberId);
      expect(loan.productId, productId);
      expect(loan.amount, 5000.0);
      expect(loan.status, 'PENDING');
    });

    test('should update loan status from PENDING to APPROVED', () async {
      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'PENDING'),
      );

      await (db.update(db.loans)..where((l) => l.id.equals(loanId))).write(
        const LoansCompanion(status: Value('APPROVED')),
      );

      final loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      expect(loan.status, 'APPROVED');
    });

    test('should update loan status from APPROVED to ACTIVE', () async {
      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'APPROVED'),
      );

      final disbursedDate = DateTime.now();
      final dueDate = disbursedDate.add(const Duration(days: 30));

      await (db.update(db.loans)..where((l) => l.id.equals(loanId))).write(
        LoansCompanion(
          status: const Value('ACTIVE'),
          disbursedDate: Value(disbursedDate),
          dueDate: Value(dueDate),
        ),
      );

      final loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      expect(loan.status, 'ACTIVE');
      expect(loan.disbursedDate, isNotNull);
      expect(loan.dueDate, isNotNull);
    });

    test('should update loan status to PAID', () async {
      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'ACTIVE'),
      );

      await (db.update(db.loans)..where((l) => l.id.equals(loanId))).write(
        const LoansCompanion(status: Value('PAID')),
      );

      final loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      expect(loan.status, 'PAID');
    });

    test('should query loans by member', () async {
      final member2Id = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Borrower 2'),
      );

      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: member2Id, productId: productId));

      final memberLoans = await (db.select(db.loans)..where((l) => l.memberId.equals(memberId))).get();
      expect(memberLoans.length, 2);
      expect(memberLoans.every((l) => l.memberId == memberId), true);
    });

    test('should query loans by status', () async {
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'PENDING'));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'ACTIVE'));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, status: 'ACTIVE'));

      final activeLoans = await (db.select(db.loans)..where((l) => l.status.equals('ACTIVE'))).get();
      expect(activeLoans.length, 2);
      expect(activeLoans.every((l) => l.status == 'ACTIVE'), true);
    });

    test('should calculate total loan amount for a member', () async {
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 5000.0));
      await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 3000.0));

      final loans = await (db.select(db.loans)..where((l) => l.memberId.equals(memberId))).get();
      final total = loans.fold<double>(0, (sum, loan) => sum + loan.amount);
      expect(total, 8000.0);
    });

    test('should delete loan', () async {
      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(memberId: memberId, productId: productId),
      );

      await (db.delete(db.loans)..where((l) => l.id.equals(loanId))).go();

      final loans = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).get();
      expect(loans, isEmpty);
    });

    test('should handle loan with null dates', () async {
      final loanId = await db.into(db.loans).insert(
        TestFixtures.createLoan(
          memberId: memberId,
          productId: productId,
          status: 'PENDING',
          disbursedDate: null,
          dueDate: null,
        ),
      );

      final loan = await (db.select(db.loans)..where((l) => l.id.equals(loanId))).getSingle();
      expect(loan.disbursedDate, isNull);
      expect(loan.dueDate, isNull);
    });
  });
}
