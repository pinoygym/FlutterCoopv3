import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';

class CollectionReportScreen extends StatelessWidget {
  const CollectionReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    // Query active loans for collection
    final query = (database.select(database.loans)..where((t) => t.status.equals('ACTIVE'))).join([
      drift.innerJoin(database.customers, database.customers.id.equalsExp(database.loans.customerId)),
    ]);

    return Scaffold(
      appBar: AppBar(title: const Text('Collection Report')),
      body: StreamBuilder<List<drift.TypedResult>>(
        stream: query.watch(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          
          final rows = snapshot.data!;
          if (rows.isEmpty) return const Center(child: Text('No active loans for collection.'));

          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final row = rows[index];
              final loan = row.readTable(database.loans);
              final customer = row.readTable(database.customers);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text('${customer.firstName} ${customer.lastName}'),
                  subtitle: Text('Due: PHP ${loan.amount}'), // Ideally show balance, not total amount
                  trailing: const Icon(Icons.check_circle_outline),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
