import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';
import 'package:intl/intl.dart';

class PaymentReportScreen extends StatelessWidget {
  const PaymentReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    // Simple query: Get all payments joined with Loan and Customer
    final query = database.select(database.payments).join([
      drift.innerJoin(database.loans, database.loans.id.equalsExp(database.payments.loanId)),
      drift.innerJoin(database.customers, database.customers.id.equalsExp(database.loans.customerId)),
    ]);

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Report')),
      body: StreamBuilder<List<drift.TypedResult>>(
        stream: query.watch(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final rows = snapshot.data!;
          if (rows.isEmpty) return const Center(child: Text('No payments recorded.'));

          // Calculate total
          final total = rows.fold<double>(0, (sum, row) => sum + row.readTable(database.payments).amount);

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
                      const Text('Total Collected', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('PHP ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    final payment = row.readTable(database.payments);
                    final customer = row.readTable(database.customers);

                    return ListTile(
                      title: Text('PHP ${payment.amount}'),
                      subtitle: Text('${customer.firstName} ${customer.lastName} - ${DateFormat('yyyy-MM-dd HH:mm').format(payment.date)}'),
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
