import 'package:loan_management_system/features/user/user_service.dart';

Future<void> main() async {
  final service = UserService();
  await service.createTestMember(
    email: 'testmember@example.com',
    password: 'TestPass123!',
    name: 'Test Member',
  );
  print('Test member created successfully');
}
