import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/features/id_station/id_station_screen.dart';

void main() {
  testWidgets('IDStationScreen renders correctly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(2000, 3000);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: IDStationScreen()));

    // Verify Title
    expect(find.text('ID Station'), findsOneWidget);

    // Initial state should say SELECT MEMBER
    expect(find.text('SELECT MEMBER'), findsOneWidget);
  });
}
