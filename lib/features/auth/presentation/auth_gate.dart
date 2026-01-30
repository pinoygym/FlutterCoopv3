import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/data_providers.dart';
import '../../dashboard/dashboard_screen.dart';
import '../../member_dashboard/screens/member_dashboard_screen.dart';
import 'screens/login_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      data: (state) {
        final session = state.session;
        if (session != null) {
          // User is logged in, now check their role
          final roleAsync = ref.watch(userRoleProvider(session.user.id));

          return roleAsync.when(
            data: (member) {
              final role = member?['role'] ?? 'MEMBER';
              if (role == 'ADMIN') {
                return const DashboardScreen();
              } else {
                return const MemberDashboardScreen();
              }
            },
            loading: () => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
            error: (err, stack) => Scaffold(
              body: Center(child: Text('Error loading user role: $err')),
            ),
          );
        }
        return const LoginScreen();
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) =>
          Scaffold(body: Center(child: Text('Auth Error: $err'))),
    );
  }
}
