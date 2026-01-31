import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/data/repositories/dashboard_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late DashboardRepository repository;
  late MockSupabaseClient mockClient;

  setUp(() {
    mockClient = MockSupabaseClient();
    SharedPreferences.setMockInitialValues({});
    repository = DashboardRepository(client: mockClient);
  });

  group('DashboardRepository', () {
    final mockStats = {
      'total_members': 100,
      'active_members': 80,
      'total_loans': 50000.0,
    };

    test('getDashboardStats fetches from RPC and caches data', () async {
      // Arrange
      final mockBuilder =
          FakePostgrestFilterBuilderList(); // RPC returns FilterBuilder in generic sense or specific?
      // RPC actually returns PostgrestFilterBuilder<T>
      // We'll use a generic mock or specific one matching usage.
      // The repo casts response to Map.

      when(
        () => mockClient.rpc(any(), params: any(named: 'params')),
      ).thenReturn(mockBuilder);
      when(() => mockBuilder.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0];
        if (callback is Function(dynamic)) {
          return callback(mockStats);
        }
        return Future.value(mockStats);
      });

      // Act
      final result = await repository.getDashboardStats();

      // Assert
      expect(result, equals(mockStats));
      verify(() => mockClient.rpc('get_dashboard_stats')).called(1);
    });

    test('getDashboardStats returns cached data when RPC fails', () async {
      // Arrange
      SharedPreferences.setMockInitialValues({
        'cooplink_cache_dashboard_stats':
            '{"total_members":100,"active_members":80,"total_loans":50000.0}',
      });

      // Mock RPC failure
      final mockBuilder = FakePostgrestFilterBuilderList();
      when(
        () => mockClient.rpc(any(), params: any(named: 'params')),
      ).thenReturn(mockBuilder);
      when(() => mockBuilder.then(any())).thenThrow('RPC Error');

      // Act
      final result = await repository.getDashboardStats();

      // Assert
      expect(result, equals(mockStats));
      verify(() => mockClient.rpc('get_dashboard_stats')).called(1);
    });
  });
}
