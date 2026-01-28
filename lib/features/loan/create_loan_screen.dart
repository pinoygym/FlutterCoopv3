import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../database/schema.dart';
import 'package:intl/intl.dart';

class CreateLoanScreen extends StatefulWidget {
  const CreateLoanScreen({super.key});

  @override
  State<CreateLoanScreen> createState() => _CreateLoanScreenState();
}

class _CreateLoanScreenState extends State<CreateLoanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  
  Member? _selectedMember;
  LoanProduct? _selectedProduct;

  // Simple preview calculation
  List<Map<String, dynamic>> _schedulePreview = [];

  void _calculateSchedule() {
    if (_selectedProduct != null && _amountController.text.isNotEmpty) {
      final amount = double.tryParse(_amountController.text) ?? 0;
      final rate = _selectedProduct!.interestRate;
      final duration = _selectedProduct!.durationDays;
      
      // Simple logic: One-time payment at end of duration with interest
      // In a real app, this would be more complex (weekly, monthly amortizations)
      final interest = amount * (rate / 100);
      final totalDue = amount + interest;
      final dueDate = DateTime.now().add(Duration(days: duration));

      setState(() {
        _schedulePreview = [
          {
            'dueDate': dueDate,
            'amount': totalDue,
            'interest': interest,
          }
        ];
      });
    }
  }

  Future<void> _createLoan() async {
    if (_formKey.currentState!.validate() && _selectedMember != null && _selectedProduct != null) {
      final database = Provider.of<AppDatabase>(context, listen: false);
      final amount = double.parse(_amountController.text);
      
      try {
        await database.transaction(() async {
          // 1. Create Loan
          await database.into(database.loans).insert(
            LoansCompanion(
              memberId: drift.Value(_selectedMember!.id),
              productId: drift.Value(_selectedProduct!.id),
              amount: drift.Value(amount),
              status: const drift.Value('PENDING'),
              disbursedDate: drift.Value(DateTime.now()), // Auto-disburse for simplicity
              dueDate: drift.Value(_schedulePreview.first['dueDate']),
            ),
          );
          // Note: RepaymentSchedule table not implemented in current schema
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Loan Created!')));
          Navigator.pop(context);
        }
      } catch (e) {
         if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    } else {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select all fields')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New Loan Application')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Member Selection
              StreamBuilder<List<Member>>(
                stream: database.select(database.members).watch(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  return DropdownButtonFormField<Member>(
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Select Member', border: OutlineInputBorder()),
                    initialValue: _selectedMember,
                    items: snapshot.data!.map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                    )).toList(),
                    onChanged: (v) => setState(() => _selectedMember = v),
                  );
                },
              ),
              const SizedBox(height: 16),
              
              // Product Selection
              StreamBuilder<List<LoanProduct>>(
                stream: database.select(database.loanProducts).watch(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const CircularProgressIndicator();
                  return DropdownButtonFormField<LoanProduct>(
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Select Loan Type', border: OutlineInputBorder()),
                    initialValue: _selectedProduct,
                    items: snapshot.data!.map((p) => DropdownMenuItem(
                      value: p,
                      child: Text('${p.name} (${p.interestRate}%)', overflow: TextOverflow.ellipsis),
                    )).toList(),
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
                decoration: const InputDecoration(labelText: 'Loan Amount (PHP)', border: OutlineInputBorder()),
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
                        const Text('Repayment Preview', style: TextStyle(fontWeight: FontWeight.bold)),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(child: Text('Due Date: ${DateFormat('yyyy-MM-dd').format(_schedulePreview[0]['dueDate'])}', overflow: TextOverflow.ellipsis)),
                            const SizedBox(width: 8),
                            Flexible(child: Text('Amount: PHP ${_schedulePreview[0]['amount'].toStringAsFixed(2)}', overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                         Text('Interest: PHP ${_schedulePreview[0]['interest'].toStringAsFixed(2)}', style: const TextStyle(color: Colors.grey)),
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
