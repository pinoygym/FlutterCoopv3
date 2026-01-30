import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/data/repositories/loan_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late LoanRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late MockPostgrestFilterBuilderList mockFilterBuilderList;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilderList = MockPostgrestFilterBuilderList();

    SharedPreferences.setMockInitialValues({});
    repository = LoanRepository(client: mockClient);

    when(() => mockClient.from(any())).thenReturn(mockQueryBuilder);
    when(
      () => mockQueryBuilder.select(any()),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.order(
        any(),
        ascending: any(named: 'ascending'),
      ),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.range(any(), any()),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.or(any()),
    ).thenReturn(mockFilterBuilderList);

    when(
      () => mockQueryBuilder.insert(any()),
    ).thenAnswer((_) => mockFilterBuilderList);

    when(
      () => mockFilterBuilderList.then(any(), onError: any(named: 'onError')),
    ).thenAnswer((invocation) {
      final callback = invocation.positionalArguments[0] as dynamic;
      return Future.value(callback([]));
    });

    when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
      final callback = invocation.positionalArguments[0] as dynamic;
      return Future.value(callback([]));
    });
  });

  group('LoanRepository', () {
    final mockLoans = [
      {'id': 1, 'amount': 5000.0, 'status': 'ACTIVE'},
    ];

    test('getLoans fetches from API', () async {
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0];
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockLoans);
        }
        return Future.value(mockLoans);
      });

      final result = await repository.getLoans();
      expect(result, equals(mockLoans));
    });

    test('createLoan calls insert', () async {
      final newLoan = {'amount': 1000.0, 'member_id': 1};

      await repository.createLoan(newLoan);

      verify(() => mockClient.from('loans')).called(1);
      verify(() => mockQueryBuilder.insert(newLoan)).called(1);
    });
  });
}
