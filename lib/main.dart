import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'database/schema.dart';
import 'features/member/member_list_screen.dart';
import 'features/loan/loan_list_screen.dart';
import 'features/reports/reports_dashboard_screen.dart';
import 'features/coop_center/coop_center_screen.dart';

Future<void> main() async {
  await dotenv.load(fileName: '.env');
  runApp(
    Provider<AppDatabase>(
      create: (context) => AppDatabase(),
      child: const LoanManagementApp(),
      dispose: (context, db) => db.close(),
    ),
  );
}

class LoanManagementApp extends StatelessWidget {
  const LoanManagementApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Loan Management System',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loan Management'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MemberListScreen()),
                );
              },
              icon: const Icon(Icons.people),
              label: const Text('Manage Members'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                   MaterialPageRoute(builder: (context) => const CoopCenterScreen()),
                );
              },
              icon: const Icon(Icons.business_center),
              label: const Text('Coop Center'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const LoanListScreen()),
                );
              },
              icon: const Icon(Icons.monetization_on),
              label: const Text('Manage Loans'),
            ),
             const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ReportsDashboardScreen()),
                );
              },
              icon: const Icon(Icons.bar_chart),
              label: const Text('View Reports'),
            ),
          ],
        ),
      ),
    );
  }
}
