import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:provider/provider.dart';

/// Creates an in-memory database for testing
AppDatabase createTestDatabase() {
  return AppDatabase(NativeDatabase.memory());
}

/// Pumps a widget with a test database provider
Future<void> pumpWidgetWithDatabase(
  WidgetTester tester,
  Widget widget,
  AppDatabase db,
) async {
  await tester.pumpWidget(
    Provider<AppDatabase>.value(
      value: db,
      child: MaterialApp(home: widget),
    ),
  );
}

/// Sets up a large screen size for widget tests to avoid overflow
void setupLargeScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 2400); 
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Custom matcher for checking if a widget exists
Matcher findsExactlyOne() => findsOneWidget;

/// Helper to wait for database operations to complete
Future<void> waitForDatabase() async {
  await Future.delayed(const Duration(milliseconds: 100));
}

/// Helper to close database and clean up
Future<void> cleanupDatabase(AppDatabase db) async {
  await db.close();
  // Allow any pending microtasks/timers related to the DB to finish
  await Future.delayed(Duration.zero);
}

/// Extension methods for easier testing
extension TestDatabaseExtensions on AppDatabase {
  /// Clears all data from all tables
  Future<void> clearAllData() async {
    await delete(payments).go();
    await delete(loans).go();
    await delete(loanProducts).go();
    await delete(tasks).go();
    await delete(proposals).go();
    await delete(projects).go();
    await delete(members).go();
  }
}
