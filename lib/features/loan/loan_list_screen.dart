import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:drift/drift.dart' as drift;
import '../../database/schema.dart';
import 'create_loan_screen.dart';
import 'loan_products_screen.dart';
import 'loan_detail_screen.dart';

class LoanListScreen extends StatelessWidget {
  const LoanListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Loans'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Loan Products',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoanProductsScreen()),
              );
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateLoanScreen()),
          );
        },
        label: const Text('New Loan'),
        icon: const Icon(Icons.add),
      ),
      body: StreamBuilder<List<drift.TypedResult>>( // Using custom query/join might be needed
        // Simple select for now, ideally we join with Customer
        stream: (database.select(database.loans)
          ..orderBy([(t) => drift.OrderingTerm(expression: t.createdAt, mode: drift.OrderingMode.desc)]))
          .join([
            drift.innerJoin(database.customers, database.customers.id.equalsExp(database.loans.customerId))
          ])
          .watch(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
             return Center(child: Text('Error: ${snapshot.error}'));
          }

          final rows = snapshot.data ?? [];
          
          if (rows.isEmpty) {
            return const Center(child: Text('No active loans.'));
          }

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
                  subtitle: Text('PHP ${loan.amount} - ${loan.status}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoanDetailScreen(loanId: loan.id)),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
