import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:loan_management_system/data/repositories/project_repository.dart';
import '../../helpers/mock_definitions.dart';

void main() {
  late ProjectRepository repository;
  late MockSupabaseClient mockClient;
  late MockSupabaseQueryBuilder mockQueryBuilder;
  late FakePostgrestFilterBuilderList fakeFilterBuilderList;

  setUp(() async {
    mockClient = MockSupabaseClient();
    mockQueryBuilder = MockSupabaseQueryBuilder();

    SharedPreferences.setMockInitialValues({});
    repository = ProjectRepository(client: mockClient);

    when(() => mockClient.from(any())).thenReturn(mockQueryBuilder);
  });

  group('ProjectRepository', () {
    final mockProjects = [
      {'id': 1, 'name': 'Community Garden', 'status': 'ACTIVE'},
    ];

    test('getProjects fetches from API', () async {
      // Create fake with mock data
      fakeFilterBuilderList = FakePostgrestFilterBuilderList(mockProjects);
      when(
        () => mockQueryBuilder.select(any()),
      ).thenReturn(fakeFilterBuilderList);

      final result = await repository.getProjects();
      expect(result, equals(mockProjects));
    });

    test('createProject calls insert', () async {
      final newProject = {'name': 'New Project'};

      // Create fake that completes successfully
      fakeFilterBuilderList = FakePostgrestFilterBuilderList([]);
      when(
        () => mockQueryBuilder.insert(any()),
      ).thenReturn(fakeFilterBuilderList);

      await repository.createProject(newProject);

      verify(() => mockClient.from('projects')).called(1);
      verify(() => mockQueryBuilder.insert(newProject)).called(1);
    });
  });
}
