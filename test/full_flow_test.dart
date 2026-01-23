import 'package:flutter/material.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:loan_management_system/main.dart';
import 'package:loan_management_system/database/schema.dart';

void main() {
  testWidgets('Full verification flow', (WidgetTester tester) async {
    // Use in-memory database for testing
    final db = AppDatabase(NativeDatabase.memory());
    
    // Pump app with injected DB
    await tester.pumpWidget(
      Provider<AppDatabase>.value(
        value: db,
        child: const LoanManagementApp(),
      ),
    );

    // 1. Add Customer
    await tester.tap(find.text('Manage Customers'));
    await tester.pumpAndSettle();
    
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'First Name *'), 'John');
    await tester.enterText(find.widgetWithText(TextFormField, 'Last Name *'), 'Doe');
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    expect(find.text('John Doe'), findsOneWidget);
    await tester.pageBack(); 
    await tester.pumpAndSettle();

    // 2. Add Loan Product
    await tester.tap(find.text('Manage Loans'));
    await tester.pumpAndSettle();

    // Try finding the gear icon
    final settingsBtn = find.byIcon(Icons.settings);
    // Alternatively look for tooltip
    // final settingsBtn = find.byTooltip('Loan Products'); 
    await tester.tap(settingsBtn);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Product Name'), 'Personal Loan');
    await tester.enterText(find.widgetWithText(TextFormField, 'Interest Rate (%)'), '10');
    await tester.enterText(find.widgetWithText(TextFormField, 'Duration (Days)'), '30');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    
    // Wait for snackbar/pop
    await tester.pumpAndSettle(const Duration(seconds: 4));

    expect(find.text('Personal Loan'), findsOneWidget);
    
    await tester.pageBack(); 
    await tester.pumpAndSettle();

    // 3. Create Loan
    await tester.tap(find.text('New Loan'));
    await tester.pumpAndSettle();

    // Select Customer
    await tester.tap(find.byType(DropdownButtonFormField<Customer>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('John Doe').last);
    await tester.pumpAndSettle();

    // Select Product
    await tester.tap(find.byType(DropdownButtonFormField<LoanProduct>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personal Loan (10.0%)').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Loan Amount (PHP)'), '1000');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Submit Application'));
    await tester.pumpAndSettle();

    // 4. Verify Loan
    expect(find.text('PHP 1000.0 - PENDING'), findsOneWidget);

    // 5. Approve & Disburse
    await tester.tap(find.text('John Doe')); // Open details
    await tester.pumpAndSettle();

    // Approve
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    
    // Disburse
    await tester.tap(find.text('Disburse'));
    await tester.pumpAndSettle();

    // 6. Pay
    await tester.tap(find.byIcon(Icons.payment));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '100');
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    
    // Wait for Payment Recorded snackbar (default 4s)
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(find.text('PHP 100.0'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 7. Verify Reports
    await tester.tap(find.text('View Reports'));
    await tester.pumpAndSettle();
    
    // Explicitly wait to ensure no transition timers
    await tester.pumpAndSettle(const Duration(seconds: 1));

    await tester.tap(find.text('Payment Report'));
    await tester.pumpAndSettle();

    expect(find.text('Total Collected'), findsOneWidget);
    expect(find.text('PHP 100.00'), findsOneWidget);
    
    // Force disposal of the app and its providers
    await tester.pumpWidget(Container());
    await tester.pumpAndSettle();
    
    await db.close();
  });
}
