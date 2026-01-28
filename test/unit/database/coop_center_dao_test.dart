import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:loan_management_system/database/schema.dart';
import '../../helpers/test_helpers.dart';
import '../../helpers/test_fixtures.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = createTestDatabase();
  });

  tearDown(() async {
    await cleanupDatabase(db);
  });

  group('Coop Center DAO Tests', () {
    late int leaderId;
    late int memberId;

    setUp(() async {
      leaderId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Project Leader'),
      );

      memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Team Member'),
      );
    });

    group('Projects', () {
      test('should create project with leader', () async {
        final projectId = await db.into(db.projects).insert(
          TestFixtures.createProject(
            title: 'Community Garden',
            description: 'Build a community garden',
            leaderId: leaderId,
          ),
        );

        final project = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).getSingle();
        expect(project.title, 'Community Garden');
        expect(project.description, 'Build a community garden');
        expect(project.leaderId, leaderId);
        expect(project.status, 'PLANNED');
        expect(project.progress, 0.0);
      });

      test('should update project status', () async {
        final projectId = await db.into(db.projects).insert(
          TestFixtures.createProject(leaderId: leaderId, status: 'PLANNED'),
        );

        await (db.update(db.projects)..where((p) => p.id.equals(projectId))).write(
          const ProjectsCompanion(status: Value('IN_PROGRESS')),
        );

        final project = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).getSingle();
        expect(project.status, 'IN_PROGRESS');
      });

      test('should update project progress', () async {
        final projectId = await db.into(db.projects).insert(
          TestFixtures.createProject(leaderId: leaderId, progress: 0.0),
        );

        await (db.update(db.projects)..where((p) => p.id.equals(projectId))).write(
          const ProjectsCompanion(progress: Value(50.0)),
        );

        final project = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).getSingle();
        expect(project.progress, 50.0);
      });

      test('should query projects by leader', () async {
        await db.into(db.projects).insert(TestFixtures.createProject(title: 'Project 1', leaderId: leaderId));
        await db.into(db.projects).insert(TestFixtures.createProject(title: 'Project 2', leaderId: leaderId));
        await db.into(db.projects).insert(TestFixtures.createProject(title: 'Project 3', leaderId: memberId));

        final leaderProjects = await (db.select(db.projects)..where((p) => p.leaderId.equals(leaderId))).get();
        expect(leaderProjects.length, 2);
      });

      test('should delete project', () async {
        final projectId = await db.into(db.projects).insert(
          TestFixtures.createProject(leaderId: leaderId),
        );

        await (db.delete(db.projects)..where((p) => p.id.equals(projectId))).go();

        final projects = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).get();
        expect(projects, isEmpty);
      });
    });

    group('Tasks', () {
      late int projectId;

      setUp(() async {
        projectId = await db.into(db.projects).insert(
          TestFixtures.createProject(leaderId: leaderId),
        );
      });

      test('should create task with assignee', () async {
        final taskId = await db.into(db.tasks).insert(
          TestFixtures.createTask(
            projectId: projectId,
            title: 'Prepare soil',
            assigneeId: memberId,
            points: 5,
          ),
        );

        final task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
        expect(task.title, 'Prepare soil');
        expect(task.projectId, projectId);
        expect(task.assigneeId, memberId);
        expect(task.status, 'TODO');
        expect(task.points, 5);
      });

      test('should create task without assignee', () async {
        final taskId = await db.into(db.tasks).insert(
          TestFixtures.createTask(
            projectId: projectId,
            title: 'Unassigned task',
            assigneeId: null,
          ),
        );

        final task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
        expect(task.assigneeId, isNull);
      });

      test('should update task status', () async {
        final taskId = await db.into(db.tasks).insert(
          TestFixtures.createTask(projectId: projectId, status: 'TODO'),
        );

        await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
          const TasksCompanion(status: Value('IN_PROGRESS')),
        );

        final task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
        expect(task.status, 'IN_PROGRESS');
      });

      test('should update task to DONE', () async {
        final taskId = await db.into(db.tasks).insert(
          TestFixtures.createTask(projectId: projectId, status: 'IN_PROGRESS'),
        );

        await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
          const TasksCompanion(status: Value('DONE')),
        );

        final task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
        expect(task.status, 'DONE');
      });

      test('should query tasks by project', () async {
        final project2Id = await db.into(db.projects).insert(
          TestFixtures.createProject(leaderId: leaderId),
        );

        await db.into(db.tasks).insert(TestFixtures.createTask(projectId: projectId, title: 'Task 1'));
        await db.into(db.tasks).insert(TestFixtures.createTask(projectId: projectId, title: 'Task 2'));
        await db.into(db.tasks).insert(TestFixtures.createTask(projectId: project2Id, title: 'Task 3'));

        final projectTasks = await (db.select(db.tasks)..where((t) => t.projectId.equals(projectId))).get();
        expect(projectTasks.length, 2);
      });

      test('should query tasks by assignee', () async {
        await db.into(db.tasks).insert(TestFixtures.createTask(projectId: projectId, assigneeId: memberId));
        await db.into(db.tasks).insert(TestFixtures.createTask(projectId: projectId, assigneeId: memberId));
        await db.into(db.tasks).insert(TestFixtures.createTask(projectId: projectId, assigneeId: leaderId));

        final memberTasks = await (db.select(db.tasks)..where((t) => t.assigneeId.equals(memberId))).get();
        expect(memberTasks.length, 2);
      });

      test('should assign task to member', () async {
        final taskId = await db.into(db.tasks).insert(
          TestFixtures.createTask(projectId: projectId, assigneeId: null),
        );

        await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
          TasksCompanion(assigneeId: Value(memberId)),
        );

        final task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
        expect(task.assigneeId, memberId);
      });
    });

    group('Proposals', () {
      test('should create proposal', () async {
        final proposalId = await db.into(db.proposals).insert(
          TestFixtures.createProposal(
            title: 'New Playground',
            description: 'Build a playground for kids',
            authorId: memberId,
          ),
        );

        final proposal = await (db.select(db.proposals)..where((p) => p.id.equals(proposalId))).getSingle();
        expect(proposal.title, 'New Playground');
        expect(proposal.description, 'Build a playground for kids');
        expect(proposal.authorId, memberId);
        expect(proposal.status, 'OPEN');
      });

      test('should create proposal linked to project', () async {
        final projectId = await db.into(db.projects).insert(
          TestFixtures.createProject(leaderId: leaderId),
        );

        final proposalId = await db.into(db.proposals).insert(
          TestFixtures.createProposal(
            projectId: projectId,
            title: 'Project Enhancement',
            authorId: memberId,
          ),
        );

        final proposal = await (db.select(db.proposals)..where((p) => p.id.equals(proposalId))).getSingle();
        expect(proposal.projectId, projectId);
      });

      test('should update proposal status', () async {
        final proposalId = await db.into(db.proposals).insert(
          TestFixtures.createProposal(authorId: memberId, status: 'OPEN'),
        );

        await (db.update(db.proposals)..where((p) => p.id.equals(proposalId))).write(
          const ProposalsCompanion(status: Value('APPROVED')),
        );

        final proposal = await (db.select(db.proposals)..where((p) => p.id.equals(proposalId))).getSingle();
        expect(proposal.status, 'APPROVED');
      });

      test('should query proposals by status', () async {
        await db.into(db.proposals).insert(TestFixtures.createProposal(authorId: memberId, status: 'OPEN'));
        await db.into(db.proposals).insert(TestFixtures.createProposal(authorId: memberId, status: 'OPEN'));
        await db.into(db.proposals).insert(TestFixtures.createProposal(authorId: memberId, status: 'APPROVED'));

        final openProposals = await (db.select(db.proposals)..where((p) => p.status.equals('OPEN'))).get();
        expect(openProposals.length, 2);
      });

      test('should query proposals by author', () async {
        await db.into(db.proposals).insert(TestFixtures.createProposal(authorId: memberId));
        await db.into(db.proposals).insert(TestFixtures.createProposal(authorId: memberId));
        await db.into(db.proposals).insert(TestFixtures.createProposal(authorId: leaderId));

        final memberProposals = await (db.select(db.proposals)..where((p) => p.authorId.equals(memberId))).get();
        expect(memberProposals.length, 2);
      });
    });
  });
}
