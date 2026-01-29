import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/member_repository.dart';
import '../data/repositories/loan_repository.dart';
import '../data/repositories/project_repository.dart';

// Repository Providers
final memberRepositoryProvider = Provider((ref) => MemberRepository());
final loanRepositoryProvider = Provider((ref) => LoanRepository());
final projectRepositoryProvider = Provider((ref) => ProjectRepository());

// State Providers (AsyncNotifiers or similar can be added here as needed)
// For now, these provide the repository instances to the UI.
