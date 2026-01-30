import 'package:flutter/material.dart';
import '../../database/supabase_service.dart';
import 'package:intl/intl.dart';

class PaymentReportScreen extends StatelessWidget {
  const PaymentReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Report')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: SupabaseService.getAllPaymentsWithDetails(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final rows = snapshot.data!;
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
