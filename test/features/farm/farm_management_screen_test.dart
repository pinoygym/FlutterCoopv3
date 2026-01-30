import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/features/farm/farm_management_screen.dart';

void main() {
  testWidgets('FarmManagementScreen renders correctly', (
    WidgetTester tester,
  ) async {
    // Provide sufficient size to render list
    tester.view.physicalSize = const Size(2000, 3000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: FarmManagementScreen()));

    // Verify Title and Header
    expect(find.text('Farm Management'), findsOneWidget);
    expect(find.text('Agricultural Assets'), findsOneWidget);

    // Verify List Items (from sample data in the screen)
    expect(find.text('Bautista Rice Terraces'), findsOneWidget);
    expect(find.text('Rice (Palay)'.toUpperCase()), findsOneWidget);
    expect(find.text('Ramon Bautista'), findsOneWidget);

    expect(find.text('La Trinidad High Peaks'), findsOneWidget);
    expect(find.text('Malagos Cacao Estate'), findsOneWidget);
  });
}
