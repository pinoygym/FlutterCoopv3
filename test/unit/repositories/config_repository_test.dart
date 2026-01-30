import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/data/repositories/config_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late ConfigRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late MockPostgrestFilterBuilder<List<Map<String, dynamic>>> mockFilterBuilder;
  late MockPostgrestTransformBuilderMap mockTransformBuilderMap;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilder = MockPostgrestFilterBuilder();
    mockTransformBuilderMap = MockPostgrestTransformBuilderMap();

    repository = ConfigRepository(client: mockClient);

    // Default mock behavior
    when(() => mockClient.from(any())).thenReturn(mockQueryBuilder);
    when(() => mockQueryBuilder.select(any())).thenReturn(mockFilterBuilder);
    when(
      () => mockFilterBuilder.eq(any(), any()),
    ).thenReturn(mockFilterBuilder);
  });

  group('ConfigRepository', () {
    test('getConfig calls correct query', () async {
      // Arrange
      // maybeSingle return a Builder, not Future
      when(
        () => mockFilterBuilder.maybeSingle(),
      ).thenReturn(mockTransformBuilderMap);
      when(() => mockTransformBuilderMap.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0];
        return callback({'value': '1.0.0'});
      });

      // Act
      final result = await repository.getConfig('min_version');

      // Assert
      expect(result, '1.0.0');
      verify(() => mockClient.from('app_config')).called(1);
    });
  });
}
