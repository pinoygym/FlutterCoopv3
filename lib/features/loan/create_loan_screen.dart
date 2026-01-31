import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/data_providers.dart';

class CreateLoanScreen extends ConsumerStatefulWidget {
  const CreateLoanScreen({super.key});

  @override
  ConsumerState<CreateLoanScreen> createState() => _CreateLoanScreenState();
}

class _CreateLoanScreenState extends ConsumerState<CreateLoanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  Map<String, dynamic>? _selectedMember;
  Map<String, dynamic>? _selectedProduct;
  late Future<List<Map<String, dynamic>>> _productsFuture;

  // Simple preview calculation
  List<Map<String, dynamic>> _schedulePreview = [];

  @override
  void initState() {
    super.initState();
    // Initialize products future using repository
    _productsFuture = ref.read(loanRepositoryProvider).getLoanProducts();
  }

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
        final repository = ref.read(loanRepositoryProvider);
        await repository.createLoan({
          'member_id': _selectedMember!['id'],
          'product_id': _selectedProduct!['id'],
          'amount': amount,
          'status': 'PENDING',
          'disbursed_date': DateTime.now()
              .toIso8601String(), // Auto-disburse for simplicity
          'due_date': _schedulePreview.first['dueDate'].toIso8601String(),
        });

        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Loan Created!')));
          Navigator.pop(context, true);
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
              FutureBuilder<List<Map<String, dynamic>>>(
                future: ref
                    .read(memberRepositoryProvider)
                    .getMembers(limit: 100),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('No members found');
                  }
                  return DropdownButtonFormField<int>(
                    key: ValueKey(
                      'member_${snapshot.data!.length}_${_selectedMember?['id']}',
                    ),
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Member',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedMember?['id'],
                    items: snapshot.data!
                        .map(
                          (c) => DropdownMenuItem<int>(
                            value: c['id'] as int,
                            child: Text(
                              c['name'] ?? 'Unknown',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedMember = snapshot.data!.firstWhere(
                          (m) => m['id'] == v,
                        );
                      });
                    },
                  );
                },
              ),
              const SizedBox(height: 16),

              // Product Selection
              FutureBuilder<List<Map<String, dynamic>>>(
                future: _productsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text('No loan types found');
                  }
                  return DropdownButtonFormField<int>(
                    key: ValueKey(
                      'product_${snapshot.data!.length}_${_selectedProduct?['id']}',
                    ),
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Loan Type',
                      border: OutlineInputBorder(),
                    ),
                    initialValue: _selectedProduct?['id'],
                    items: snapshot.data!
                        .map(
                          (p) => DropdownMenuItem<int>(
                            value: p['id'] as int,
                            child: Text(
                              '${p['name']} (${p['interest_rate']}%)',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      setState(() {
                        _selectedProduct = snapshot.data!.firstWhere(
                          (p) => p['id'] == v,
                        );
                      });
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
