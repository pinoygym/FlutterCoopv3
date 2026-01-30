import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'Unknown';
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: Center(child: Text('Logged in as: $email')),
    );
  }
}
