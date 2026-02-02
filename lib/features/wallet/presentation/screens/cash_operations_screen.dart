import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'send_money_screen.dart'; // Reuse WalletQRScannerScreen
import '../../../../features/member_dashboard/services/qr_service.dart';
import '../../../../providers/data_providers.dart';

class CashOperationsScreen extends ConsumerStatefulWidget {
  const CashOperationsScreen({super.key});

  @override
  ConsumerState<CashOperationsScreen> createState() =>
      _CashOperationsScreenState();
}

class _CashOperationsScreenState extends ConsumerState<CashOperationsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  Map<String, dynamic>? _member;
  bool _isSearching = false;
  bool _isProcessing = false;
  String? _searchError;
  bool _isCashIn = true; // Toggle between Cash In/Out

  @override
  void dispose() {
    _amountController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _searchByPhone(String phone) async {
    setState(() {
      _isSearching = true;
      _searchError = null;
      _member = null;
    });

    try {
      final member = await ref
          .read(walletRepositoryProvider)
          .findMemberByPhone(phone);
      setState(() {
        if (member == null) {
          _searchError = 'Member not found';
        } else {
          _member = member;
        }
      });
    } catch (e) {
      setState(() => _searchError = 'Error: $e');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _searchByQr(String qrCode) async {
    setState(() {
      _isSearching = true;
      _searchError = null;
      _member = null;
    });

    try {
      final qrData = QRService.parseQRData(qrCode);
      final memberId = qrData['id'];

      if (memberId == null) {
        setState(() => _searchError = 'Invalid QR Code: No ID found');
        return;
      }

      final dbId = int.tryParse(memberId.toString());
      if (dbId == null) {
        setState(() => _searchError = 'Invalid Member ID format');
        return;
      }

      final member = await ref
          .read(walletRepositoryProvider)
          .findMemberById(dbId);

      setState(() {
        if (member == null) {
          _searchError = 'Member not found';
        } else {
          _member = member;
        }
      });
    } catch (e) {
      setState(() => _searchError = 'Error: $e');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _processTransaction() async {
    if (!_formKey.currentState!.validate() || _member == null) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid amount')));
      return;
    }

    setState(() => _isProcessing = true);

    try {
      if (_isCashIn) {
        await ref
            .read(walletRepositoryProvider)
            .cashIn(
              memberId: _member!['id'],
              amount: amount,
              note: _noteController.text.trim(),
            );
      } else {
        await ref
            .read(walletRepositoryProvider)
            .cashOut(
              memberId: _member!['id'],
              amount: amount,
              note: _noteController.text.trim(),
            );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_isCashIn ? "Cash In" : "Cash Out"} successful!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = _isCashIn ? Colors.green : Colors.orange;

    return Scaffold(
      appBar: AppBar(title: const Text('Cash Operations')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Operation Toggle
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('Cash In'),
                    icon: Icon(Icons.download),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('Cash Out'),
                    icon: Icon(Icons.upload),
                  ),
                ],
                selected: {_isCashIn},
                onSelectionChanged: (Set<bool> newSelection) {
                  setState(() {
                    _isCashIn = newSelection.first;
                  });
                },
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith<Color?>((
                    states,
                  ) {
                    if (states.contains(WidgetState.selected)) {
                      return _isCashIn
                          ? Colors.green.shade100
                          : Colors.orange.shade100;
                    }
                    return null;
                  }),
                ),
              ),
              const SizedBox(height: 16),

              // Member Search
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Member',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _phoneController,
                              decoration: const InputDecoration(
                                labelText: 'Phone Number',
                                prefixIcon: Icon(Icons.phone),
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.phone,
                              onFieldSubmitted: _searchByPhone,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed: () {
                              final text = _phoneController.text.trim();
                              if (text.isNotEmpty) _searchByPhone(text);
                            },
                            icon: const Icon(Icons.search),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const WalletQRScannerScreen(),
                                ),
                              );
                              if (result != null && result is String) {
                                _searchByQr(result);
                              }
                            },
                            icon: const Icon(Icons.qr_code_scanner),
                          ),
                        ],
                      ),
                      if (_isSearching)
                        const Padding(
                          padding: EdgeInsets.all(8.0),
                          child: LinearProgressIndicator(),
                        ),
                      if (_searchError != null)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            _searchError!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      if (_member != null) ...[
                        const SizedBox(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: const Icon(Icons.person, color: Colors.blue),
                          ),
                          title: Text(_member!['name'] ?? 'Unknown Member'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_member!['email'] ?? ''),
                              Text(
                                'Current Balance: ₱${_member!['wallet_balance'] ?? 0}',
                              ),
                            ],
                          ),
                          trailing: const Icon(
                            Icons.check_circle,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Transaction Details
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        '${_isCashIn ? "Cash In" : "Cash Out"} Amount',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _amountController,
                        decoration: InputDecoration(
                          labelText: 'Amount (PHP)',
                          prefixText: '₱ ',
                          border: const OutlineInputBorder(),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: primaryColor,
                              width: 2,
                            ),
                          ),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Enter amount';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Invalid number';
                          }
                          return null;
                        },
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: 'Reference / Note',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _isProcessing || _member == null
                    ? null
                    : _processTransaction,
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(_isCashIn ? Icons.add_circle : Icons.remove_circle),
                label: Text(
                  _isProcessing
                      ? 'Processing...'
                      : 'CONFIRM ${_isCashIn ? "CASH IN" : "CASH OUT"}',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
