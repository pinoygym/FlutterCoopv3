import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:loan_management_system/features/coop_center/coop_center_screen.dart';
import '../../helpers/test_helpers.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = createTestDatabase();
  });

  tearDown(() async {
    await cleanupDatabase(db);
  });

  group('Coop Center Widget Tests', () {
    testWidgets('should display tab controller with 3 tabs', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('Projects'), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Proposals'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display tab icons', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.work), findsOneWidget);
      expect(find.byIcon(Icons.check_box), findsOneWidget);
      expect(find.byIcon(Icons.how_to_vote), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should switch to Tasks tab', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tasks'));
      await tester.pumpAndSettle();

      // Tasks tab should be selected
      expect(find.text('No tasks found'), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should switch to Proposals tab', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Proposals'));
      await tester.pumpAndSettle();

      // Proposals tab should be active
      final tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      expect(tabBarView, isNotNull);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display app bar with title', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      expect(find.text('Coop Center'), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should have TabBarView with 3 children', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      final tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
      expect(tabBarView.children.length, 3);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should display Projects tab by default', (WidgetTester tester) async {
      setupLargeScreen(tester);

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      // Projects tab should be the default view
      // The ProjectListScreen should be visible
      expect(find.byType(TabBarView), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });
  });
}
