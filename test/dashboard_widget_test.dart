import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/features/dashboard/dashboard_screen.dart';

void main() {
  testWidgets('DashboardScreen renders correctly', (WidgetTester tester) async {
    // Provide a large surface to avoid overflow in tests
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    // 1. Verify Header Text
    expect(find.text('AVAILABLE BALANCE'), findsOneWidget);
    
    // 2. Verify Currency Formatting (PHP)
    // We expect the symbol ₱. Note: depending on test environment font, it might be text.
    expect(find.textContaining('₱'), findsWidgets);
    expect(find.textContaining('15,420.50'), findsOneWidget);

    // 3. Verify Menu Grid Items
    expect(find.text('Manage Members'), findsOneWidget);
    expect(find.text('Manage Loans'), findsOneWidget);
    expect(find.text('Coop Center'), findsOneWidget);
    expect(find.text('View Reports'), findsOneWidget);
    
    // 4. Verify Promos
    expect(find.text('Promos for You'), findsOneWidget);
    expect(find.text('CASHBACK BONANZA'), findsOneWidget);

    await tester.pumpWidget(Container());
    await tester.pumpAndSettle();
  });
}
