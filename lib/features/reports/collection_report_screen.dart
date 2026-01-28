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
      drift.innerJoin(database.members, database.members.id.equalsExp(database.loans.memberId)),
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
              final member = row.readTable(database.members);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text('${member.name}', overflow: TextOverflow.ellipsis),
                  subtitle: Text('Due: PHP ${loan.amount.toStringAsFixed(2)}', overflow: TextOverflow.ellipsis),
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
