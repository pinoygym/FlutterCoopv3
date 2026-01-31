import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/data/repositories/loan_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late LoanRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late FakePostgrestFilterBuilderList fakeFilterBuilderList;

  setUp(() async {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();

    SharedPreferences.setMockInitialValues({});
    repository = LoanRepository(client: mockClient);

    when(() => mockClient.from(any())).thenReturn(mockQueryBuilder);
  });

  group('LoanRepository', () {
    final mockLoans = [
      {'id': 1, 'amount': 5000.0, 'status': 'ACTIVE'},
    ];

    test('getLoans fetches from API', () async {
      // Create fake with mock data
      fakeFilterBuilderList = FakePostgrestFilterBuilderList(mockLoans);
      when(
        () => mockQueryBuilder.select(any()),
      ).thenReturn(fakeFilterBuilderList);

      final result = await repository.getLoans();
      expect(result, equals(mockLoans));
    });

    test('createLoan calls insert', () async {
      final newLoan = {'amount': 1000.0, 'member_id': 1};

      // Create fake that completes successfully
      fakeFilterBuilderList = FakePostgrestFilterBuilderList([]);
      when(
        () => mockQueryBuilder.insert(any()),
      ).thenReturn(fakeFilterBuilderList);

      await repository.createLoan(newLoan);

      verify(() => mockClient.from('loans')).called(1);
      verify(() => mockQueryBuilder.insert(newLoan)).called(1);
    });
  });
}
