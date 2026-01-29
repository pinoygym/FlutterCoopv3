import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/features/dashboard/dashboard_screen.dart';

void main() {
  testWidgets('DashboardScreen renders correctly', (WidgetTester tester) async {
    // Provide a large surface to avoid overflow in tests
    tester.view.physicalSize = const Size(1080, 5000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    // 1. Verify Header Text
    expect(find.text('Cooperative Overview'), findsOneWidget);

    // 2. Verify Stats Cards
    expect(find.text('Total Members'), findsOneWidget);
    expect(find.text('Active Members'), findsOneWidget);
    expect(find.text('Total Funds'), findsOneWidget);

    // 3. Verify Currency Formatting (PHP)
    // We expect the symbol ₱.
    expect(find.textContaining('₱'), findsWidgets);

    // 4. Verify Main Sections
    expect(find.text('Financial Growth'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text('Recent Activity'), findsOneWidget);

    // 5. Verify Quick Action Buttons
    expect(find.text('Register New Member'), findsOneWidget);
    expect(find.text('Generate Weekly Report'), findsOneWidget);
    expect(find.text('Issue ID Card'), findsOneWidget);
  });
}
