import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/member_repository.dart';
import '../data/repositories/loan_repository.dart';
import '../data/repositories/project_repository.dart';
import '../data/repositories/dashboard_repository.dart';
import '../data/repositories/reports_repository.dart';
import '../data/repositories/inbox_repository.dart';
import '../data/repositories/member_dashboard_repository.dart';
import '../data/repositories/qr_scanner_repository.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/config_repository.dart';
import '../logic/version_check_service.dart';

import '../features/wallet/data/repositories/wallet_repository.dart';
import '../features/auth/services/biometric_service.dart';
import '../features/auth/services/pin_service.dart';
import '../features/philippines_settings/services/philippines_settings_service.dart';

// Repository Providers
final authRepositoryProvider = Provider((ref) => AuthRepository());
final memberRepositoryProvider = Provider((ref) => MemberRepository());
final loanRepositoryProvider = Provider((ref) => LoanRepository());
final projectRepositoryProvider = Provider((ref) => ProjectRepository());
final dashboardRepositoryProvider = Provider((ref) => DashboardRepository());
final reportsRepositoryProvider = Provider((ref) => ReportsRepository());
final inboxRepositoryProvider = Provider((ref) => InboxRepository());
final memberDashboardRepositoryProvider = Provider(
  (ref) => MemberDashboardRepository(),
);
final qrScannerRepositoryProvider = Provider((ref) => QRScannerRepository());
final walletRepositoryProvider = Provider((ref) => WalletRepository());
final configRepositoryProvider = Provider(
  (ref) => ConfigRepository(client: Supabase.instance.client),
);

// Service Providers
final versionCheckServiceProvider = Provider((ref) {
  return VersionCheckService(ref.watch(configRepositoryProvider));
});

final biometricServiceProvider = Provider((ref) => BiometricService());
final pinServiceProvider = Provider((ref) => PinService());
final philippinesSettingsServiceProvider = Provider(
  (ref) => PhilippinesSettingsService(),
);

// Auth Providers
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final userRoleProvider = FutureProvider.family<Map<String, dynamic>?, String>((
  ref,
  userId,
) {
  return ref.watch(memberDashboardRepositoryProvider).getCurrentMemberProfile();
});
