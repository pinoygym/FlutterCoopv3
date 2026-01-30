import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';

class CollectionReportScreen extends ConsumerWidget {
  const CollectionReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Collection Report')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ref.read(loanRepositoryProvider).getLoans(limit: 100),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final allLoans = snapshot.data ?? [];
          // Filter for active loans in memory
          final rows = allLoans.where((l) => l['status'] == 'ACTIVE').toList();

          if (rows.isEmpty) {
            return const Center(child: Text('No active loans for collection.'));
          }

          return ListView.builder(
            itemCount: rows.length,
            itemBuilder: (context, index) {
              final loan = rows[index];
              final member = loan['members'] ?? {'name': 'Unknown'};
              final amount = loan['amount'] ?? 0;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(
                    '${member['name']}',
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    'Due: PHP ${amount.toStringAsFixed(2)}',
                    overflow: TextOverflow.ellipsis,
                  ),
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
