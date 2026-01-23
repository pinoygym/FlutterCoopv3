import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:loan_management_system/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('End-to-end loan management flow', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();

    // 1. Create a Customer
    await tester.tap(find.text('Manage Customers'));
    await tester.pumpAndSettle();
    
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'First Name *'), 'John');
    await tester.enterText(find.widgetWithText(TextFormField, 'Last Name *'), 'Doe');
    await tester.tap(find.text('Save Customer'));
    await tester.pumpAndSettle();

    // Verify Customer Added
    expect(find.text('John Doe'), findsOneWidget);
    await tester.pageBack(); // Back to Home
    await tester.pumpAndSettle();

    // 2. Create Loan Product
    await tester.tap(find.text('Manage Loans'));
    await tester.pumpAndSettle();

    // Open Settings (Loan Products)
    final settingsIcon = find.byTooltip('Loan Products'); // We set tooltip in the code
    if (findsOneWidget.matches(settingsIcon, {})) {
       await tester.tap(settingsIcon);
    } else {
       // Fallback: try finding by icon directly if tooltip fails or different
       await tester.tap(find.byIcon(Icons.settings));
    }
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Product Name'), 'Personal Loan');
    await tester.enterText(find.widgetWithText(TextFormField, 'Interest Rate (%)'), '10');
    await tester.enterText(find.widgetWithText(TextFormField, 'Duration (Days)'), '30');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    // Close Dialog? The code uses Navigator.pop(context) so we should be back on Product List?
    // Checking code: yes, _addLoanProduct calls Navigator.pop
    // Wait for snackbar
    await tester.pumpAndSettle(const Duration(seconds: 2));
    
    // Check product listed
    expect(find.text('Personal Loan'), findsOneWidget);
    await tester.pageBack(); // Back to Loan List
    await tester.pumpAndSettle();

    // 3. Create Loan
    await tester.tap(find.text('New Loan'));
    await tester.pumpAndSettle();

    // Select Customer (Dropdowns are tricky in tests, simplified flow)
    await tester.tap(find.byType(DropdownButtonFormField<dynamic>).first); // Customer dropdown
    await tester.pumpAndSettle();
    await tester.tap(find.text('John Doe').last); // Select item
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<dynamic>).last); // Product dropdown
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personal Loan (10.0%)').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Loan Amount (PHP)'), '1000');
    await tester.pumpAndSettle(); // Let calculation run

    await tester.tap(find.text('Submit Application'));
    await tester.pumpAndSettle();

    // 4. Verify Loan in List
    expect(find.text('PHP 1000.0 - PENDING'), findsOneWidget);

    // 5. Approve & Disburse
    await tester.tap(find.text('John Doe')); // Open Detail
    await tester.pumpAndSettle();

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Disburse'));
    await tester.pumpAndSettle();
    
    // Status should be ACTIVE now? The UI updates?
    // We would need to match Text('Status: ACTIVE') or similar
    // The Detail screen header says "Status: ${loan.status}"

    // 6. Make Payment
    await tester.tap(find.byIcon(Icons.payment));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '500');
    await tester.tap(find.text('Pay'));
    await tester.pumpAndSettle();

    // Check payment in list
    expect(find.text('PHP 500.0'), findsOneWidget);

    await tester.pageBack(); // Back to Loan List
    await tester.pumpAndSettle();
    await tester.pageBack(); // Back to Home
    await tester.pumpAndSettle();

    // 7. Verify Report
    await tester.tap(find.text('View Reports'));
    await tester.pumpAndSettle();
    
    await tester.tap(find.text('Payment Report'));
    await tester.pumpAndSettle();

    expect(find.text('Total Collected'), findsOneWidget);
    expect(find.text('PHP 500.00'), findsOneWidget);
  });
}
