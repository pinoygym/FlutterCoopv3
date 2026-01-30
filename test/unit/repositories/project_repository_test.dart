import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/data/repositories/project_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late ProjectRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late MockPostgrestFilterBuilderList mockFilterBuilderList;

  setUp(() {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();
    mockFilterBuilderList = MockPostgrestFilterBuilderList();

    SharedPreferences.setMockInitialValues({});
    repository = ProjectRepository(client: mockClient);

    registerFallbackValue((dynamic _) {});
    registerFallbackValue(StackTrace.empty);

    when(() => mockClient.from(any())).thenReturn(mockQueryBuilder);
    when(
      () => mockQueryBuilder.select(any()),
    ).thenReturn(mockFilterBuilderList);
    when(() => mockQueryBuilder.select()).thenReturn(mockFilterBuilderList);
    when(
      () => mockQueryBuilder.insert(any()),
    ).thenAnswer((_) => mockFilterBuilderList);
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
      () => mockFilterBuilderList.ilike(any(), any()),
    ).thenReturn(mockFilterBuilderList);
    when(
      () => mockFilterBuilderList.eq(any(), any()),
    ).thenReturn(mockFilterBuilderList);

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

  group('ProjectRepository', () {
    final mockProjects = [
      {'id': 1, 'name': 'Community Garden', 'status': 'ACTIVE'},
    ];

    test('getProjects fetches from API', () async {
      when(() => mockFilterBuilderList.then(any())).thenAnswer((invocation) {
        final callback = invocation.positionalArguments[0];
        if (callback is Function(List<Map<String, dynamic>>)) {
          callback(mockProjects);
        }
        return Future.value(mockProjects);
      });

      final result = await repository.getProjects();
      expect(result, equals(mockProjects));
    });

    test('createProject calls insert', () async {
      final newProject = {'name': 'New Project'};

      await repository.createProject(newProject);

      verify(() => mockClient.from('projects')).called(1);
      verify(() => mockQueryBuilder.insert(newProject)).called(1);
    });
  });
}
