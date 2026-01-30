import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loan_management_system/features/member/member_list_screen.dart';

void main() {
  group('Member List Widgets Tests', () {
    testWidgets('StatusChip renders correctly for ACTIVE', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: StatusChip(status: 'ACTIVE')),
          ),
        ),
      );

      expect(find.text('ACTIVE'), findsOneWidget);
      final textWidget = tester.widget<Text>(find.text('ACTIVE'));
      expect(textWidget.style?.color, Colors.green);
    });

    testWidgets('StatusChip renders correctly for INACTIVE', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: StatusChip(status: 'INACTIVE')),
          ),
        ),
      );

      expect(find.text('INACTIVE'), findsOneWidget);
      final textWidget = tester.widget<Text>(find.text('INACTIVE'));
      expect(textWidget.style?.color, Colors.grey);
    });

    testWidgets('MemberCard renders member details', (
      WidgetTester tester,
    ) async {
      final member = {
        'name': 'John Doe',
        'email': 'john@example.com',
        'status': 'ACTIVE',
        'role': 'MEMBER',
      };

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: MemberCard(
                member: member,
                onTap: () {},
                onLongPress: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('john@example.com'), findsOneWidget);
      expect(find.text('MEMBER'), findsOneWidget);
      expect(find.text('ACTIVE'), findsOneWidget);
    });
  });
}
