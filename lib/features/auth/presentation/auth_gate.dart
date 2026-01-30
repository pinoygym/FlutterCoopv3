import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../dashboard/dashboard_screen.dart';
import '../../member_dashboard/screens/member_dashboard_screen.dart';
import 'screens/login_screen.dart';
import '../services/auth_service.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final session = snapshot.data!.session;
          if (session != null) {
            // User is logged in, now check their role
            return FutureBuilder<Map<String, dynamic>?>(
              future: _getUserRole(session.user.id),
              builder: (context, roleSnapshot) {
                if (roleSnapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                final member = roleSnapshot.data;
                final role =
                    member?['role'] ??
                    'MEMBER'; // Default to MEMBER if not found

                if (role == 'ADMIN') {
                  return const DashboardScreen();
                } else {
                  return const MemberDashboardScreen();
                }
              },
            );
          }
        }
        return const LoginScreen();
      },
    );
  }

  Future<Map<String, dynamic>?> _getUserRole(String userId) async {
    try {
      final response = await Supabase.instance.client
          .from('members')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      return response;
    } catch (e) {
      debugPrint('Error fetching user role: $e');
      return null;
    }
  }
}
