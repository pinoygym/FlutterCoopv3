import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';
import 'package:intl/intl.dart';

class PaymentReportScreen extends ConsumerWidget {
  const PaymentReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Report')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ref.read(reportsRepositoryProvider).getAllPaymentsWithDetails(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final rows = snapshot.data ?? [];
          if (rows.isEmpty) {
            return const Center(child: Text('No payments recorded.'));
          }

          // Calculate total
          final total = rows.fold<double>(
            0,
            (sum, row) => sum + (row['amount'] as num).toDouble(),
          );

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                color: Colors.blue.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Collected',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'PHP ${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final payment = rows[index];
                    final loan = payment['loans'] ?? {};
                    final member = loan['members'] ?? {'name': 'Unknown'};
                    final dateStr = payment['date'];
                    final date = dateStr != null
                        ? DateTime.tryParse(dateStr)
                        : DateTime.now();

                    return ListTile(
                      title: Text('PHP ${payment['amount']}'),
                      subtitle: Text(
                        '${member['name']} - ${DateFormat('yyyy-MM-dd HH:mm').format(date!)}',
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
