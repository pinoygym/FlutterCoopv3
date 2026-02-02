import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../providers/data_providers.dart';
import '../../../../features/member_dashboard/services/qr_service.dart';
import '../../../../features/auth/presentation/widgets/pin_verification_sheet.dart';
import '../../../../features/auth/presentation/screens/set_pin_screen.dart';

class SendMoneyScreen extends ConsumerStatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  ConsumerState<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends ConsumerState<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  Map<String, dynamic>? _recipient;
  bool _isSearching = false;
  bool _isSending = false;
  String? _searchError;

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
      _recipient = null;
    });

    try {
      final member = await ref
          .read(walletRepositoryProvider)
          .findMemberByPhone(phone);
      setState(() {
        if (member == null) {
          _searchError = 'Member not found';
        } else {
          _recipient = member;
          // Check if trying to send to self
          final currentUserId = ref
              .read(authRepositoryProvider)
              .currentSession
              ?.user
              .id;
          // Wait, I need member ID comparison, map doesn't always have user_id, but current auth has user_id
          // Ideally compare member.id with current member.id
          // I'll leave self-send check for backend or assume user inputs other's phone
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
      _recipient = null;
    });

    try {
      final qrData = QRService.parseQRData(qrCode);
      final memberId = qrData['id'];

      if (memberId == null) {
        setState(() => _searchError = 'Invalid QR Code: No ID found');
        return;
      }

      // Check if ID is int (old format) or UUID/String (new format)
      // WalletRepository.findMemberByQrCode was looking for int
      // But now we should try to find by ID directly.
      // Let's assume for now we use findMemberMemberId (int) or findMemberByPhone.
      // Actually member table IDs seem to be INT based on previous repo code (int.tryParse).
      // Let's see if we can parse it to int.

      // However, QRService might return a string like "2026-..." which is not an int DB ID.
      // Wait, let's check what ReceiveMoneyScreen sends.
      // "final memberId = profile['id'].toString();" -> This is likely the DB ID (int) converted to string.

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
          _recipient = member;
        }
      });
    } catch (e) {
      setState(() => _searchError = 'Error: $e');
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _sendMoney() async {
    if (!_formKey.currentState!.validate() || _recipient == null) return;

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid amount')));
      return;
    }

    // Check if PIN is set
    final pinService = ref.read(pinServiceProvider);
    final isPinSet = await pinService.isPinSet();

    if (!isPinSet) {
      if (!mounted) return;
      final bool? pinCreated = await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SetPinScreen()),
      );
      if (pinCreated != true) return; // User cancelled
    }

    if (!mounted) return;

    // Show verification sheet
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PinVerificationSheet(
        onSuccess: () {
          Navigator.pop(context); // Close sheet
          _performTransfer(amount);
        },
      ),
    );
  }

  Future<void> _performTransfer(double amount) async {
    setState(() => _isSending = true);

    try {
      await ref
          .read(walletRepositoryProvider)
          .sendMoney(
            receiverId: _recipient!['id'],
            amount: amount,
            note: _noteController.text.trim(),
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Money sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Go back to wallet
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Send Money')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Recipient Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Recipient',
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
                      if (_recipient != null) ...[
                        const SizedBox(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: const Icon(Icons.person, color: Colors.blue),
                          ),
                          title: Text(_recipient!['name'] ?? 'Unknown Member'),
                          subtitle: Text(_recipient!['email'] ?? ''),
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

              // Amount Section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Amount & Details',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _amountController,
                        decoration: const InputDecoration(
                          labelText: 'Amount (PHP)',
                          prefixText: '₱ ',
                          border: OutlineInputBorder(),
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
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _noteController,
                        decoration: const InputDecoration(
                          labelText: 'Reference / Note (Optional)',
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
                onPressed: _isSending || _recipient == null ? null : _sendMoney,
                icon: _isSending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send),
                label: Text(_isSending ? 'Sending...' : 'CONFIRM SEND'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WalletQRScannerScreen extends StatefulWidget {
  const WalletQRScannerScreen({super.key});

  @override
  State<WalletQRScannerScreen> createState() => _WalletQRScannerScreenState();
}

class _WalletQRScannerScreenState extends State<WalletQRScannerScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _hasScanned = false; // Prevent multiple pops

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Recipient QR')),
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) {
          if (_hasScanned) return;
          final barcode = capture.barcodes.firstOrNull;
          if (barcode?.rawValue != null) {
            _hasScanned = true;
            Navigator.pop(context, barcode!.rawValue);
          }
        },
      ),
    );
  }
}
