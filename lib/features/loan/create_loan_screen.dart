import 'package:flutter/material.dart';
import '../../database/supabase_service.dart';
import 'package:intl/intl.dart';

class CreateLoanScreen extends StatefulWidget {
  const CreateLoanScreen({super.key});

  @override
  State<CreateLoanScreen> createState() => _CreateLoanScreenState();
}

class _CreateLoanScreenState extends State<CreateLoanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  Map<String, dynamic>? _selectedMember;
  Map<String, dynamic>? _selectedProduct;

  // Simple preview calculation
  List<Map<String, dynamic>> _schedulePreview = [];

  void _calculateSchedule() {
    if (_selectedProduct != null && _amountController.text.isNotEmpty) {
      final amount = double.tryParse(_amountController.text) ?? 0;
      final rate = (_selectedProduct!['interest_rate'] as num).toDouble();
      final duration = (_selectedProduct!['duration_days'] as num).toInt();

      // Simple logic: One-time payment at end of duration with interest
      final interest = amount * (rate / 100);
      final totalDue = amount + interest;
      final dueDate = DateTime.now().add(Duration(days: duration));

      setState(() {
        _schedulePreview = [
          {'dueDate': dueDate, 'amount': totalDue, 'interest': interest},
        ];
      });
    }
  }

  Future<void> _createLoan() async {
    if (_formKey.currentState!.validate() &&
        _selectedMember != null &&
        _selectedProduct != null) {
      final amount = double.parse(_amountController.text);

      try {
        await SupabaseService.createLoan({
          'member_id': _selectedMember!['id'],
          'product_id': _selectedProduct!['id'],
          'amount': amount,
          'status': 'PENDING',
          'disbursed_date': DateTime.now()
              .toIso8601String(), // Auto-disburse for simplicity
          'due_date': _schedulePreview.first['dueDate'].toIso8601String(),
        });
        // Note: RepaymentSchedule table not implemented in current schema

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Loan Created!')));
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select all fields')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Loan Application')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Member Selection
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: SupabaseService.getMembersStream(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return DropdownButtonFormField<Map<String, dynamic>>(
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Member',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedMember,
                    items: snapshot.data!
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(
                              c['name'] ?? 'Unknown',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => _selectedMember = v),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Product Selection
              FutureBuilder<List<Map<String, dynamic>>>(
                future: SupabaseService.getLoanProducts(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const CircularProgressIndicator();
                  }
                  return DropdownButtonFormField<Map<String, dynamic>>(
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Loan Type',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedProduct,
                    items: snapshot.data!
                        .map(
                          (p) => DropdownMenuItem(
                            value: p,
                            child: Text(
                              '${p['name']} (${p['interest_rate']}%)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() => _selectedProduct = v);
                      _calculateSchedule();
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Loan Amount (PHP)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
                onChanged: (_) => _calculateSchedule(),
              ),

              const SizedBox(height: 24),

              if (_schedulePreview.isNotEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Repayment Preview',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Due Date: ${DateFormat('yyyy-MM-dd').format(_schedulePreview[0]['dueDate'])}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Amount: PHP ${_schedulePreview[0]['amount'].toStringAsFixed(2)}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Interest: PHP ${_schedulePreview[0]['interest'].toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _createLoan,
                child: const Text('Submit Application'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
