import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/features/inbox/screens/inbox_screen.dart';
import 'package:loan_management_system/providers/data_providers.dart';
import 'package:loan_management_system/data/repositories/inbox_repository.dart';
import 'package:loan_management_system/data/repositories/member_dashboard_repository.dart';

// Mocks
class MockInboxRepository extends Mock implements InboxRepository {}

class MockMemberDashboardRepository extends Mock
    implements MemberDashboardRepository {}

void main() {
  late MockInboxRepository mockInboxRepo;
  late MockMemberDashboardRepository mockMemberRepo;

  setUp(() {
    mockInboxRepo = MockInboxRepository();
    mockMemberRepo = MockMemberDashboardRepository();

    // Default responses
    when(() => mockInboxRepo.getMessages()).thenAnswer((_) async => []);
    when(() => mockInboxRepo.getNotifications()).thenAnswer((_) async => []);
    when(
      () => mockInboxRepo.getUnreadCountStream(),
    ).thenAnswer((_) => Stream.value(0));
    when(() => mockMemberRepo.getCurrentMemberProfile()).thenAnswer(
      (_) async => {
        'id': 'member-123',
        'user_id': 'user-123',
        'name': 'Test User',
      },
    );
  });

  Widget createWidgetUnderTest() {
    return ProviderScope(
      overrides: [
        inboxRepositoryProvider.overrideWithValue(mockInboxRepo),
        memberDashboardRepositoryProvider.overrideWithValue(mockMemberRepo),
      ],
      child: const MaterialApp(home: InboxScreen()),
    );
  }

  group('InboxScreen', () {
    testWidgets('renders tabs correctly', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      // Tab text is dynamic like "Messages (0)"
      expect(find.textContaining('Messages ('), findsOneWidget);
      expect(find.textContaining('Notifications ('), findsOneWidget);
    });

    testWidgets('displays empty state when no messages', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('No messages yet'), findsOneWidget);
    });

    testWidgets('displays list of messages when data exists', (tester) async {
      final now = DateTime.now().toIso8601String();
      when(() => mockInboxRepo.getMessages()).thenAnswer(
        (_) async => [
          {
            'id': 'msg-1',
            'sender_id': 'admin',
            'recipient_id': 'member-123',
            'subject': 'Welcome to Coop!',
            'body': 'Glad to have you.',
            'created_at': now,
            'updated_at': now,
            'read_at': null,
            'sender': {'name': 'Admin'},
            'recipient': {'name': 'Test User'},
          },
        ],
      );

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Coop!'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
    });
  });
}
