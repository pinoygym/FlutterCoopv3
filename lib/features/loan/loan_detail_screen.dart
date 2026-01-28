import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../database/schema.dart';
import 'package:intl/intl.dart';

class LoanDetailScreen extends StatefulWidget {
  final int loanId;

  const LoanDetailScreen({super.key, required this.loanId});

  @override
  State<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends State<LoanDetailScreen> {
  
  Future<void> _updateStatus(String newStatus) async {
    final database = Provider.of<AppDatabase>(context, listen: false);
    final companion = LoansCompanion(
      status: drift.Value(newStatus),
      disbursedDate: newStatus == 'ACTIVE' ? drift.Value(DateTime.now()) : const drift.Value.absent(),
      dueDate: newStatus == 'ACTIVE' ? drift.Value(DateTime.now().add(const Duration(days: 30))) : const drift.Value.absent(),
    );
    await (database.update(database.loans)..where((t) => t.id.equals(widget.loanId)))
      .write(companion);
  }

  Future<void> _recordPayment(double amount) async {
      final database = Provider.of<AppDatabase>(context, listen: false);
      await database.into(database.payments).insert(
        PaymentsCompanion(
          loanId: drift.Value(widget.loanId),
          amount: drift.Value(amount),
        )
      );
      // Ideally update loan status checks here
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment Recorded')));
      }
  }

  void _showPaymentDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record Payment'),
        content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Amount')
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _recordPayment(double.parse(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text('Pay'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    // JOIN loan with member and product
    final query = (database.select(database.loans)..where((t) => t.id.equals(widget.loanId))).join([
      drift.innerJoin(database.members, database.members.id.equalsExp(database.loans.memberId)),
      drift.innerJoin(database.loanProducts, database.loanProducts.id.equalsExp(database.loans.productId)),
    ]);

    return Scaffold(
      appBar: AppBar(title: const Text('Loan Details')),
      body: StreamBuilder<List<drift.TypedResult>>(
        stream: query.watch(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.isEmpty) return const Center(child: Text('Loan not found'));

          final row = snapshot.data!.first;
          final loan = row.readTable(database.loans);
          final member = row.readTable(database.members);
          final product = row.readTable(database.loanProducts);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Card(
                  child: ListTile(
                    title: Text(member.name, style: Theme.of(context).textTheme.headlineSmall),
                    subtitle: Text('Product: ${product.name}\nStatus: ${loan.status}'),
                    trailing: Text('PHP ${loan.amount}', style: Theme.of(context).textTheme.titleLarge),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (loan.status == 'PENDING')
                      ElevatedButton(
                        onPressed: () => _updateStatus('APPROVED'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Approve'),
                      ),
                     if (loan.status == 'PENDING')
                      ElevatedButton(
                        onPressed: () => _updateStatus('REJECTED'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Reject'),
                      ),
                    if (loan.status == 'APPROVED')
                      ElevatedButton(
                        onPressed: () => _updateStatus('ACTIVE'),
                        child: const Text('Disburse'),
                      ),
                  ],
                ),
                
                const SizedBox(height: 24),
                const Text('Payments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Expanded(
                  child: StreamBuilder<List<Payment>>(
                    stream: (database.select(database.payments)..where((t) => t.loanId.equals(widget.loanId))).watch(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();
                      final payments = snapshot.data!;
                      return ListView.builder(
                        itemCount: payments.length,
                        itemBuilder: (context, index) {
                          final p = payments[index];
                          return ListTile(
                            title: Text('PHP ${p.amount}'),
                            subtitle: Text(DateFormat('yyyy-MM-dd').format(p.date)),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showPaymentDialog,
        child: const Icon(Icons.payment),
      ),
    );
  }
}
