import 'package:mocktail/mocktail.dart';
import 'package:loan_management_system/data/repositories/member_repository.dart';
import 'package:loan_management_system/data/repositories/loan_repository.dart';
import 'package:loan_management_system/data/repositories/dashboard_repository.dart';
import 'package:loan_management_system/data/repositories/auth_repository.dart';
import 'package:loan_management_system/data/repositories/inbox_repository.dart';
import 'package:loan_management_system/data/repositories/project_repository.dart';
import 'package:loan_management_system/data/repositories/config_repository.dart';

class MockMemberRepository extends Mock implements MemberRepository {}

class MockLoanRepository extends Mock implements LoanRepository {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockInboxRepository extends Mock implements InboxRepository {}

class MockProjectRepository extends Mock implements ProjectRepository {}

class MockConfigRepository extends Mock implements ConfigRepository {}
