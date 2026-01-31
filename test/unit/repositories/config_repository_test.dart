import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/data/repositories/config_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late ConfigRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late MockPostgrestFilterBuilder<List<Map<String, dynamic>>> mockFilterBuilder;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilder = MockPostgrestFilterBuilder();

    repository = ConfigRepository(client: mockClient);

    // Using thenAnswer for ALL builder methods to bypass mocktail's Future detection.
    when(() => mockClient.from(any())).thenAnswer((_) => mockQueryBuilder);
    when(
      () => mockQueryBuilder.select(any()),
    ).thenAnswer((_) => mockFilterBuilder);
    when(
      () => mockFilterBuilder.eq(any(), any()),
    ).thenAnswer((_) => mockFilterBuilder);

    registerFallbackValue(Uri.parse('http://localhost'));
  });

  group('ConfigRepository', () {
    test('getConfig calls correct query', () async {
      final mockTransform = MockPostgrestTransformBuilderMapNullable();
      when(
        () => mockFilterBuilder.maybeSingle(),
      ).thenAnswer((_) => mockTransform);

      // When maybeSingle() is awaited, it calls .then(onValue).
      when(() => mockTransform.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        final dynamic result = callback({'value': '1.0.0'});
        // IMPORTANT: The return value of maybeSingle().then(...) MUST BE A FUTURE.
        return result is Future ? result : Future.value(result);
      });

      final result = await repository.getConfig('min_version');

      expect(result, '1.0.0');
      verify(() => mockClient.from('app_config')).called(1);
    });

    test('getConfig returns null when key not found', () async {
      final mockTransform = MockPostgrestTransformBuilderMapNullable();
      when(
        () => mockFilterBuilder.maybeSingle(),
      ).thenAnswer((_) => mockTransform);

      when(() => mockTransform.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0] as dynamic;
        final dynamic result = callback(null);
        return result is Future ? result : Future.value(result);
      });

      final result = await repository.getConfig('non_existent');

      expect(result, isNull);
    });
  });
}
