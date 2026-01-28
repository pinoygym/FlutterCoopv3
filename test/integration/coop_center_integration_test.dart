import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:provider/provider.dart';
import 'package:loan_management_system/database/schema.dart';
import 'package:loan_management_system/features/coop_center/coop_center_screen.dart';
import '../helpers/test_helpers.dart';
import '../helpers/test_fixtures.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = createTestDatabase();
  });

  tearDown(() async {
    await cleanupDatabase(db);
  });

  group('Coop Center Integration Tests', () {
    testWidgets('should create project with leader', (WidgetTester tester) async {
      setupLargeScreen(tester);

      // Create leader
      final leaderId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Project Leader'),
      );

      // Create project
      final projectId = await db.into(db.projects).insert(
        TestFixtures.createProject(
          title: 'Community Garden',
          description: 'Build a garden',
          leaderId: leaderId,
        ),
      );

      await pumpWidgetWithDatabase(tester, const CoopCenterScreen(), db);
      await tester.pumpAndSettle();

      // Verify project exists in database
      final project = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).getSingle();
      expect(project.title, 'Community Garden');
      expect(project.leaderId, leaderId);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should add tasks to project', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final leaderId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Leader'),
      );

      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Member'),
      );

      final projectId = await db.into(db.projects).insert(
        TestFixtures.createProject(leaderId: leaderId),
      );

      // Add tasks
      await db.into(db.tasks).insert(
        TestFixtures.createTask(
          projectId: projectId,
          title: 'Task 1',
          assigneeId: memberId,
        ),
      );

      await db.into(db.tasks).insert(
        TestFixtures.createTask(
          projectId: projectId,
          title: 'Task 2',
          assigneeId: null,
        ),
      );

      // Verify tasks created
      final tasks = await (db.select(db.tasks)..where((t) => t.projectId.equals(projectId))).get();
      expect(tasks.length, 2);
      expect(tasks[0].title, 'Task 1');
      expect(tasks[1].title, 'Task 2');

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should assign tasks to members', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final leaderId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Leader'),
      );

      final memberId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Assignee'),
      );

      final projectId = await db.into(db.projects).insert(
        TestFixtures.createProject(leaderId: leaderId),
      );

      final taskId = await db.into(db.tasks).insert(
        TestFixtures.createTask(
          projectId: projectId,
          title: 'Unassigned Task',
          assigneeId: null,
        ),
      );

      // Assign task
      await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
        TasksCompanion(assigneeId: Value(memberId)),
      );

      // Verify assignment
      final task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
      expect(task.assigneeId, memberId);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should update task status', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final leaderId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Leader'),
      );

      final projectId = await db.into(db.projects).insert(
        TestFixtures.createProject(leaderId: leaderId),
      );

      final taskId = await db.into(db.tasks).insert(
        TestFixtures.createTask(
          projectId: projectId,
          status: 'TODO',
        ),
      );

      // Update to IN_PROGRESS
      await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
        const TasksCompanion(status: Value('IN_PROGRESS')),
      );

      var task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
      expect(task.status, 'IN_PROGRESS');

      // Update to DONE
      await (db.update(db.tasks)..where((t) => t.id.equals(taskId))).write(
        const TasksCompanion(status: Value('DONE')),
      );

      task = await (db.select(db.tasks)..where((t) => t.id.equals(taskId))).getSingle();
      expect(task.status, 'DONE');

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should create and manage proposals', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final authorId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Author'),
      );

      final proposalId = await db.into(db.proposals).insert(
        TestFixtures.createProposal(
          title: 'New Initiative',
          description: 'A new community initiative',
          authorId: authorId,
          status: 'OPEN',
        ),
      );

      // Verify proposal created
      var proposal = await (db.select(db.proposals)..where((p) => p.id.equals(proposalId))).getSingle();
      expect(proposal.title, 'New Initiative');
      expect(proposal.status, 'OPEN');

      // Update proposal status
      await (db.update(db.proposals)..where((p) => p.id.equals(proposalId))).write(
        const ProposalsCompanion(status: Value('APPROVED')),
      );

      proposal = await (db.select(db.proposals)..where((p) => p.id.equals(proposalId))).getSingle();
      expect(proposal.status, 'APPROVED');

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });

    testWidgets('should track project progress', (WidgetTester tester) async {
      setupLargeScreen(tester);

      final leaderId = await db.into(db.members).insert(
        TestFixtures.createMember(name: 'Leader'),
      );

      final projectId = await db.into(db.projects).insert(
        TestFixtures.createProject(
          leaderId: leaderId,
          status: 'PLANNED',
          progress: 0.0,
        ),
      );

      // Start project
      await (db.update(db.projects)..where((p) => p.id.equals(projectId))).write(
        const ProjectsCompanion(
          status: Value('IN_PROGRESS'),
          progress: Value(25.0),
        ),
      );

      var project = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).getSingle();
      expect(project.status, 'IN_PROGRESS');
      expect(project.progress, 25.0);

      // Update progress
      await (db.update(db.projects)..where((p) => p.id.equals(projectId))).write(
        const ProjectsCompanion(progress: Value(75.0)),
      );

      project = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).getSingle();
      expect(project.progress, 75.0);

      // Complete project
      await (db.update(db.projects)..where((p) => p.id.equals(projectId))).write(
        const ProjectsCompanion(
          status: Value('COMPLETED'),
          progress: Value(100.0),
        ),
      );

      project = await (db.select(db.projects)..where((p) => p.id.equals(projectId))).getSingle();
      expect(project.status, 'COMPLETED');
      expect(project.progress, 100.0);

      await tester.pumpWidget(Container());
      await tester.pumpAndSettle();
    });
  });
}
