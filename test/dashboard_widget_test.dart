import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/features/dashboard/dashboard_screen.dart';
import 'package:loan_management_system/data/repositories/dashboard_repository.dart';
import 'package:loan_management_system/data/repositories/auth_repository.dart';
import 'package:loan_management_system/providers/data_providers.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockDashboardRepository mockDashboardRepository;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockDashboardRepository = MockDashboardRepository();
    mockAuthRepository = MockAuthRepository();

    // Mock response for getDashboardStats
    when(() => mockDashboardRepository.getDashboardStats()).thenAnswer(
      (_) async => {
        'total_members': 150,
        'active_members': 142,
        'total_loans_amount': 500000.0,
      },
    );
  });

  testWidgets('DashboardScreen renders correctly', (WidgetTester tester) async {
    // Provide a large surface to avoid overflow in tests
    tester.view.physicalSize = const Size(1080, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            mockDashboardRepository,
          ),
          authRepositoryProvider.overrideWithValue(mockAuthRepository),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    // Initial pump to start loading
    await tester.pump();
    // Finish all timers and animations
    await tester.pumpAndSettle();

    // 1. Verify Header Text
    expect(find.text('Cooperative Overview'), findsOneWidget);

    // 2. Verify Stats Cards
    expect(find.text('Total Members'), findsOneWidget);
    expect(find.text('Active Members'), findsOneWidget);
    expect(find.text('Total Loans'), findsOneWidget);

    // Verify mocked values
    expect(find.text('150'), findsOneWidget);
    expect(find.text('142'), findsOneWidget);

    // 3. Verify Currency Formatting (PHP)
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

  testWidgets('DashboardScreen shows BottomNavigationBar on mobile', (
    WidgetTester tester,
  ) async {
    // Set a mobile size (e.g., 400x800)
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardRepositoryProvider.overrideWithValue(
            mockDashboardRepository,
          ),
          authRepositoryProvider.overrideWithValue(mockAuthRepository),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // Verify BottomNavigationBar is present
    expect(find.byType(BottomNavigationBar), findsOneWidget);

    // Verify some items in the bottom bar
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Members'), findsOneWidget);
    expect(find.text('Loans'), findsOneWidget);
  });
}
