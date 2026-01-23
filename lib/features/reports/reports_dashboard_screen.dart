import 'package:flutter/material.dart';
import 'payment_report_screen.dart';
import 'collection_report_screen.dart';

class ReportsDashboardScreen extends StatelessWidget {
  const ReportsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Payment Report'),
            subtitle: const Text('View all collected payments'),
            onTap: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PaymentReportScreen()),
              );
            },
          ),
          const Divider(),
          // Placeholder for Collection Report
          ListTile(
            leading: const Icon(Icons.list_alt),
            title: const Text('Collection Report'),
            subtitle: const Text('Loans due for collection'),
            onTap: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CollectionReportScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
}
