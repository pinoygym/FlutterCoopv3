import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:drift/native.dart';
import 'package:provider/provider.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:loan_management_system/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Tests', () {
    testWidgets('Complete loan lifecycle e2e test', (WidgetTester tester) async {
      // Use in-memory database for e2e test
      final db = AppDatabase(NativeDatabase.memory());

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        Provider<AppDatabase>.value(
          value: db,
          child: const app.LoanManagementApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Create a Member
      await tester.tap(find.text('Manage Members'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Full Name *'), 'John Doe');
      await tester.tap(find.text('Save Member'));
      await tester.pumpAndSettle();

      // Verify Member Added
      expect(find.text('John Doe'), findsOneWidget);
      await tester.pageBack(); // Back to Home
      await tester.pumpAndSettle();

      // 2. Create Loan Product
      await tester.tap(find.text('Manage Loans'));
      await tester.pumpAndSettle();

      // Open Settings (Loan Products)
      final settingsIcon = find.byTooltip('Loan Products');
      if (findsOneWidget.matches(settingsIcon, {})) {
         await tester.tap(settingsIcon);
      } else {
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

      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Check product listed
      expect(find.text('Personal Loan'), findsOneWidget);
      await tester.pageBack(); // Back to Loan List
      await tester.pumpAndSettle();

      // 3. Create Loan
      await tester.tap(find.text('New Loan'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      // Select Member
      await tester.tap(find.text('Select Member'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('John Doe').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Select Loan Type'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Personal Loan (10.0%)').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Loan Amount (PHP)'), '1000');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit Application'));
      await tester.pumpAndSettle();

      // 4. Verify Loan in List
      expect(find.text('PHP 1000.0 - PENDING'), findsOneWidget);

      // 5. Approve & Disburse
      await tester.tap(find.text('John Doe'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Disburse'));
      await tester.pumpAndSettle();
      
      await tester.pageBack();
      await tester.pumpAndSettle();
      
      expect(find.text('PHP 1000.0 - ACTIVE'), findsOneWidget);

      // 6. Make Payment
      await tester.tap(find.byIcon(Icons.payment));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '500');
      await tester.tap(find.text('Pay'));
      await tester.pumpAndSettle();

      // Check payment in list
      expect(find.text('PHP 500.0'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // 7. Verify Report
      await tester.tap(find.text('View Reports'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.text('Payment Report'));
      await tester.pumpAndSettle();

      expect(find.text('Total Collected'), findsOneWidget);
      expect(find.text('PHP 500.00'), findsOneWidget);

      // Cleanup
      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
      await db.close();
    });

    testWidgets('Complete member lifecycle e2e test', (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        Provider<AppDatabase>.value(
          value: db,
          child: const app.LoanManagementApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Create member
      await tester.tap(find.text('Manage Members'));
      await tester.pumpAndSettle();
      
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Full Name *'), 'Alice Smith');
      await tester.tap(find.text('Save Member'));
      await tester.pumpAndSettle();

      expect(find.text('Alice Smith'), findsOneWidget);

      // Edit member
      await tester.tap(find.text('Alice Smith'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextFormField, 'Full Name *'), 'Alice Johnson');
      await tester.tap(find.text('Save Member'));
      await tester.pumpAndSettle();

      expect(find.text('Alice Johnson'), findsOneWidget);

      // Cleanup
      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
      await db.close();
    });

    testWidgets('Multi-user workflow e2e test', (WidgetTester tester) async {
      final db = AppDatabase(NativeDatabase.memory());

      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        Provider<AppDatabase>.value(
          value: db,
          child: const app.LoanManagementApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Create multiple members
      await tester.tap(find.text('Manage Members'));
      await tester.pumpAndSettle();

      for (int i = 1; i <= 3; i++) {
        await tester.tap(find.byIcon(Icons.add));
        await tester.pumpAndSettle();

        await tester.enterText(find.widgetWithText(TextFormField, 'Full Name *'), 'Member $i');
        await tester.tap(find.text('Save Member'));
        await tester.pumpAndSettle();
      }

      // Verify all members created
      expect(find.text('Member 1'), findsOneWidget);
      expect(find.text('Member 2'), findsOneWidget);
      expect(find.text('Member 3'), findsOneWidget);

      // Cleanup
      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
      await db.close();
    });
  });
}
