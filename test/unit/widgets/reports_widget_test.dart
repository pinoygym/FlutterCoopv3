import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:loan_management_system/features/reports/payment_report_screen.dart';
import 'package:loan_management_system/features/reports/collection_report_screen.dart';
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

  group('Reports Widget Tests', () {
    testWidgets('PaymentReportScreen shows empty state', (WidgetTester tester) async {
      setupLargeScreen(tester);
      await pumpWidgetWithDatabase(tester, const PaymentReportScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('No payments recorded.'), findsOneWidget);
      expect(find.text('Total Collected'), findsNothing);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('PaymentReportScreen shows payment data', (WidgetTester tester) async {
       setupLargeScreen(tester);

       // Create data
       final memberId = await db.into(db.members).insert(TestFixtures.createMember());
       final productId = await db.into(db.loanProducts).insert(TestFixtures.createLoanProduct());
       final loanId = await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId));
       
       await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 1000.0));
       await db.into(db.payments).insert(TestFixtures.createPayment(loanId: loanId, amount: 500.0));

       await pumpWidgetWithDatabase(tester, const PaymentReportScreen(), db);
       await tester.pumpAndSettle();

       expect(find.text('PHP 1500.00'), findsOneWidget); // Total

       await tester.pumpWidget(Container());
       await tester.pumpAndSettle();
    });

    testWidgets('CollectionReportScreen shows correct metrics', (WidgetTester tester) async {
      setupLargeScreen(tester);

      // Create data: 1 active loan (1000), 1 paid loan (500)
       final memberId = await db.into(db.members).insert(TestFixtures.createMember());
       final productId = await db.into(db.loanProducts).insert(TestFixtures.createLoanProduct());
       
       await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 1000.0, status: 'ACTIVE'));
       await db.into(db.loans).insert(TestFixtures.createLoan(memberId: memberId, productId: productId, amount: 500.0, status: 'PAID'));

      await pumpWidgetWithDatabase(tester, const CollectionReportScreen(), db);
      await tester.pumpAndSettle();

      // Verify metrics present
      // Based on implementation, it lists items, doesn't show a total header yet.
      // We check for the list items.
      expect(find.textContaining('1000.00'), findsOneWidget);
      // The paid loan (500) should NOT be shown as it filters for ACTIVE
      expect(find.textContaining('500.0'), findsNothing); 
      // Member name from TestFixtures is 'John Doe'
      expect(find.text('John Doe'), findsOneWidget);
      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });
  });
}
