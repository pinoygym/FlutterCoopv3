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
    
    // Set a large enough surface size
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    
    // Pump app with injected DB
    await tester.pumpWidget(
      Provider<AppDatabase>.value(
        value: db,
        child: const LoanManagementApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Add Member
    print('DEBUG: Step 1 - Add Member');
    await tester.tap(find.text('Manage Members'));
    await tester.pumpAndSettle();
    
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name *'), 'John Doe');
    await tester.tap(find.text('Save Member'));
    await tester.pumpAndSettle();

    expect(find.text('John Doe'), findsOneWidget);
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();

    // 2. Add Loan Product
    print('DEBUG: Step 2 - Add Loan Product');
    await tester.tap(find.text('Manage Loans'));
    await tester.pumpAndSettle();

    // Try finding the gear icon
    print('DEBUG: Finding Settings Button');
    final settingsBtn = find.byTooltip('Loan Products'); 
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
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();

    // 3. Create Loan
    print('DEBUG: Entering New Loan Screen');
    await tester.tap(find.text('New Loan'));
    await tester.pumpAndSettle();
    
    print('DEBUG: Waiting for StreamBuilder');
    await tester.pump(const Duration(seconds: 1)); 
    await tester.pumpAndSettle();

    // Select Member
    print('DEBUG: Tapping Select Member Dropdown');
    await tester.tap(find.text('Select Member'));
    print('DEBUG: Selecting John Doe');
    await tester.pumpAndSettle();
    await tester.tap(find.text('John Doe').last);
    await tester.pumpAndSettle();

    // Select Product
    print('DEBUG: Tapping Select Loan Type Dropdown');
    await tester.tap(find.text('Select Loan Type'));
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
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '100');
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();
    
    // Wait for Payment Recorded snackbar (default 4s)
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(find.textContaining('100.0'), findsOneWidget);

    // Navigate back to Dashboard (from Details -> List -> Dashboard)
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();

    // 7. Verify Reports
    await tester.tap(find.textContaining('Reports'));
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
