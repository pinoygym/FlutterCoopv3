import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/data_providers.dart';

class LoanDetailScreen extends ConsumerStatefulWidget {
  final int loanId;

  const LoanDetailScreen({super.key, required this.loanId});

  @override
  ConsumerState<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends ConsumerState<LoanDetailScreen> {
  Future<void> _updateStatus(String newStatus) async {
    try {
      final repository = ref.read(loanRepositoryProvider);

      // Note: The repository should ideally handle these side-effects or we should pass the full map.
      // For now, I'll stick to the existing logic but using the repository.
      // However, current updateLoanStatus in repository only takes 'status'.
      // I should probably update the repository or just use a generic update method.
      // Let's check ProjectRepository, it has updateProject(int id, Map<String, dynamic> project).
      // LoanRepository only has updateLoanStatus(int id, String status).

      // I'll update LoanRepository to have a generic updateLoan method first.

      await repository.updateLoanStatus(widget.loanId, newStatus);

      if (mounted) setState(() {}); // Refresh UI
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _recordPayment(double amount) async {
    try {
      final repository = ref.read(loanRepositoryProvider);
      await repository.recordPayment({
        'loan_id': widget.loanId,
        'amount': amount,
        'date': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        setState(() {}); // Refresh UI to show new payment
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Payment Recorded')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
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
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _recordPayment(double.parse(controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text('Pay'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Loan Details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: ref.read(loanRepositoryProvider).getLoanById(widget.loanId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No loan data found'));
          }

          final loan = snapshot.data!;
          final member = loan['members'] ?? {'name': 'Unknown'};
          final product = loan['loan_products'] ?? {'name': 'Unknown'};
          final amount = loan['amount'] ?? 0;
          final status = loan['status'] ?? 'UNKNOWN';

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Card(
                  child: ListTile(
                    title: Text(
                      member['name'] ?? 'Unknown',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    subtitle: Text(
                      'Product: ${product['name']}\nStatus: $status',
                    ),
                    trailing: Text(
                      'PHP $amount',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (status == 'PENDING')
                      ElevatedButton(
                        onPressed: () => _updateStatus('APPROVED'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                        ),
                        child: const Text('Approve'),
                      ),
                    if (status == 'PENDING')
                      ElevatedButton(
                        onPressed: () => _updateStatus('REJECTED'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('Reject'),
                      ),
                    if (status == 'APPROVED')
                      ElevatedButton(
                        onPressed: () => _updateStatus('ACTIVE'),
                        child: const Text('Disburse'),
                      ),
                  ],
                ),

                const SizedBox(height: 24),
                const Text(
                  'Payments',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: ref
                        .read(loanRepositoryProvider)
                        .getPaymentsForLoan(widget.loanId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text('No payments recorded'),
                        );
                      }
                      final payments = snapshot.data!;
                      return ListView.builder(
                        itemCount: payments.length,
                        itemBuilder: (context, index) {
                          final p = payments[index];
                          final dateStr = p['date'];
                          DateTime? date = dateStr != null
                              ? DateTime.tryParse(dateStr)
                              : null;
                          return ListTile(
                            title: Text('PHP ${p['amount']}'),
                            subtitle: Text(
                              date != null
                                  ? DateFormat('yyyy-MM-dd').format(date)
                                  : 'No Date',
                            ),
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
