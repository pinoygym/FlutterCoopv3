import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/features/member/member_list_screen.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // 1. Mock local storage (required for Supabase init)
    SharedPreferences.setMockInitialValues({});

    // 2. Load env vars
    await dotenv.load(fileName: '.env');

    // 3. Initialize Supabase
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
  });

  group('Member CRUD Integration Tests (Supabase)', () {
    // Unique name to avoid collisions
    final testName = 'T-${DateTime.now().millisecondsSinceEpoch}';
    final updatedName = '$testName-U';

    tearDownAll(() async {
      // Cleanup: Delete any test members created during this session
      final client = Supabase.instance.client;
      await client.from('members').delete().eq('name', testName);
      await client.from('members').delete().eq('name', updatedName);
    });

    testWidgets('Complete Member Lifecycle: Create, View, Edit, Delete', (
      WidgetTester tester,
    ) async {
      // --- SETUP SCREEN ---
      // Use a screen size that ensures the FAB is visible
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const MaterialApp(home: MemberListScreen()));
      await tester.pumpAndSettle();

      // --- CREATE MEMBER ---
      // 1. Tap add button
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // 2. Fill form
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name *'),
        testName,
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'test@integration.com',
      );
      await tester.pumpAndSettle();

      // 3. Save
      await tester.tap(find.text('Save Member'));
      await tester.pumpAndSettle();

      // Wait for network stream to sync
      debugPrint('Waiting for list update (Create)...');
      await Future.delayed(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      debugPrint('Create wait done');

      // Check if we back on list
      expect(find.text('Members'), findsOneWidget);

      // Verify refresh triggered
      expect(find.text('Member list updated'), findsOneWidget);

      // Scroll to find the item if needed
      await tester.scrollUntilVisible(
        find.text(testName),
        500.0,
        scrollable: find.byType(Scrollable),
      );

      // 4. Verify in list
      expect(find.text(testName), findsOneWidget);

      // --- VERIFY DATABASE (Backend check) ---
      final client = Supabase.instance.client;
      final confirmInsert = await client
          .from('members')
          .select()
          .eq('name', testName);
      expect(
        confirmInsert,
        isNotEmpty,
        reason: 'Member should exist in Supabase DB',
      );

      // --- EDIT MEMBER ---
      // 1. Tap the member to edit
      await tester.tap(find.text(testName));
      await tester.pumpAndSettle();

      // 2. Update name
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name *'),
        updatedName,
      );
      await tester.pumpAndSettle();

      // 3. Save
      await tester.tap(find.text('Save Member'));
      await tester.pumpAndSettle();

      // Wait for network stream to sync
      debugPrint('Waiting for list update (Edit)...');
      await Future.delayed(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      debugPrint('Edit wait done');

      // Verify refresh triggered
      expect(find.text('Member list updated'), findsOneWidget);

      // Scroll to find the item if needed
      await tester.scrollUntilVisible(
        find.text(updatedName),
        500.0,
        scrollable: find.byType(Scrollable),
      );

      // 4. Verify list update
      expect(find.text(updatedName), findsOneWidget);
      expect(find.text(testName), findsNothing);

      // --- DELETE MEMBER ---
      // 1. Long press to delete
      await tester.longPress(find.text(updatedName));
      await tester.pumpAndSettle();

      // 2. Confirm deletion dialog
      expect(find.text('Delete Member?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // 3. Verify removal from list
      // Note: Supabase deletion might take a split second to reflect if using streams,
      // but pumpAndSettle should handle it if the stream updates.
      expect(find.text(updatedName), findsNothing);

      // 4. Verify removal from DB
      final confirmDelete = await client
          .from('members')
          .select()
          .eq('name', updatedName);
      expect(
        confirmDelete,
        isEmpty,
        reason: 'Member should be removed from Supabase DB',
      );
    });
  });
}
