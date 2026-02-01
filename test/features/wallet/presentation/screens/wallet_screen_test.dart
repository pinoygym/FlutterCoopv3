import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:bpaco_coop_one/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:bpaco_coop_one/providers/data_providers.dart';
import 'package:bpaco_coop_one/features/wallet/data/repositories/wallet_repository.dart';
import 'package:bpaco_coop_one/features/wallet/data/models/transaction_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Mock WalletRepository
class MockWalletRepository extends WalletRepository {
  MockWalletRepository() : super(client: null);

  @override
  Future<List<TransactionModel>> getTransactions() async {
    return [
      TransactionModel(
        id: 1,
        amount: 100.0,
        type: 'CASH_IN',
        status: 'COMPLETED',
        createdAt: DateTime.now(),
      ),
      TransactionModel(
        id: 2,
        amount: 50.0,
        type: 'CASH_OUT',
        status: 'COMPLETED',
        createdAt: DateTime.now(),
      ),
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    // Initialize Supabase with mock credentials for testing
    // Required because WalletRepository constructor calls Supabase.instance.client if not provided
    try {
      await Supabase.initialize(
        url: 'https://test.supabase.co',
        anonKey: 'test-anon-key',
      );
    } catch (_) {
      // Ignore if already initialized
    }
  });

  testWidgets('WalletScreen renders correctly for Mock Member', (
    WidgetTester tester,
  ) async {
    // Mock User using the gotrue User class
    final mockUser = User(
      id: 'test-user-id',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
    );

    final mockSession = Session(
      accessToken: 'test-token',
      tokenType: 'bearer',
      user: mockUser,
    );

    final mockAuthState = AuthState(AuthChangeEvent.signedIn, mockSession);

    // Mock Member Profile
    final mockProfile = {
      'id': 123,
      'wallet_balance': 500.0,
      'role': 'MEMBER',
      'name': 'Test User',
    };

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
          authStateProvider.overrideWith((ref) => Stream.value(mockAuthState)),
          userRoleProvider(
            'test-user-id',
          ).overrideWith((ref) => Future.value(mockProfile)),
        ],
        child: const MaterialApp(home: WalletScreen()),
      ),
    );

    // Pump to allow Futures/Streams to resolve
    await tester.pumpAndSettle();

    // Verify Title
    expect(find.text('My Wallet'), findsOneWidget);

    // Verify Balance
    expect(find.textContaining('₱500.00'), findsOneWidget);

    // Verify Action Buttons
    expect(find.text('Send'), findsOneWidget);
    expect(find.text('Receive'), findsOneWidget);

    // Verify Admin Button is ABSENT (Role = MEMBER)
    expect(find.text('Admin'), findsNothing);

    // Verify Transaction Icons
    expect(find.byIcon(Icons.download), findsOneWidget); // Cash In
    expect(find.byIcon(Icons.upload), findsOneWidget); // Cash Out
  });

  testWidgets('WalletScreen renders correctly for Mock Admin', (
    WidgetTester tester,
  ) async {
    final mockUser = User(
      id: 'admin-user-id',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
    );

    final mockSession = Session(
      accessToken: 'test-token-admin',
      tokenType: 'bearer',
      user: mockUser,
    );

    final mockAuthState = AuthState(AuthChangeEvent.signedIn, mockSession);

    final mockProfile = {
      'id': 999,
      'wallet_balance': 10000.0,
      'role': 'ADMIN',
      'name': 'Admin User',
    };

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          walletRepositoryProvider.overrideWithValue(MockWalletRepository()),
          authStateProvider.overrideWith((ref) => Stream.value(mockAuthState)),
          userRoleProvider(
            'admin-user-id',
          ).overrideWith((ref) => Future.value(mockProfile)),
        ],
        child: const MaterialApp(home: WalletScreen()),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Balance
    expect(find.textContaining('₱10,000.00'), findsOneWidget);

    // Verify Admin Button is PRESENT (Role = ADMIN)
    expect(find.text('Admin'), findsOneWidget);
  });
}
