import 'package:bpaco_coop_one/features/user/user_service.dart';

Future<void> main() async {
  final service = UserService();
  await service.createTestMember(
    email: 'testmember@example.com',
    password: 'TestPass123!',
    name: 'Test Member',
  );
  // ignore: avoid_print
  print('Test member created successfully');
}
