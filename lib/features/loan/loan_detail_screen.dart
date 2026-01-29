import 'package:flutter/material.dart';
import '../../database/supabase_service.dart';
import 'package:intl/intl.dart';

class LoanDetailScreen extends StatefulWidget {
  final int loanId;

  const LoanDetailScreen({super.key, required this.loanId});

  @override
  State<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends State<LoanDetailScreen> {
  Future<void> _updateStatus(String newStatus) async {
    try {
      final updates = {
        'status': newStatus,
        if (newStatus == 'ACTIVE')
          'disbursed_date': DateTime.now().toIso8601String(),
        if (newStatus == 'ACTIVE')
          'due_date': DateTime.now()
              .add(const Duration(days: 30))
              .toIso8601String(),
      };

      await SupabaseService.updateLoan(widget.loanId, updates);
      if (mounted) setState(() {}); // Refresh UI
    } catch (e) {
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
      await SupabaseService.createPayment({
        'loan_id': widget.loanId,
        'amount': amount,
        'date': DateTime.now().toIso8601String(),
      });

      if (mounted) {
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
        future: SupabaseService.getLoan(widget.loanId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Handle error or empty
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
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
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: SupabaseService.getPaymentsStream(widget.loanId),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const SizedBox();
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
