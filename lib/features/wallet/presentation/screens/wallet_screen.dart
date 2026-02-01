import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../providers/data_providers.dart';
import '../../data/models/transaction_model.dart';
import 'send_money_screen.dart';
import 'receive_money_screen.dart';
import 'cash_operations_screen.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'en_PH',
    symbol: '₱',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Wallet'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.refresh(walletRepositoryProvider);
              // Trigger profile refresh if needed
              // ref.refresh(userRoleProvider(userId));
            },
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final authState = ref.watch(authStateProvider);

          return authState.when(
            data: (state) {
              if (state.session?.user == null) {
                return const Center(child: Text('Please login to view wallet'));
              }
              final userId = state.session!.user.id;

              // We use userRoleProvider (which fetches profile) to get balance
              final profileAsync = ref.watch(userRoleProvider(userId));

              return profileAsync.when(
                data: (profile) {
                  if (profile == null) {
                    return const Center(
                      child: Text('Member profile not found'),
                    );
                  }

                  final double balance =
                      (profile['wallet_balance'] as num?)?.toDouble() ?? 0.0;
                  final String role = profile['role'] ?? 'MEMBER';
                  final bool isAdmin =
                      role == 'ADMIN' || role == 'BUSINESS_CENTER';
                  final int memberId = profile['id'];

                  return Column(
                    children: [
                      _buildBalanceCard(balance, isAdmin),
                      const Divider(),
                      Expanded(child: _TransactionList(memberId: memberId)),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(child: Text('Error: $e')),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('Auth Error: $e')),
          );
        },
      ),
    );
  }

  Widget _buildBalanceCard(double balance, bool isAdmin) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Text(
              'Current Balance',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              _currencyFormat.format(balance),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionButton(
                  icon: Icons.send,
                  label: 'Send',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SendMoneyScreen()),
                  ),
                ),
                _buildActionButton(
                  icon: Icons.qr_code,
                  label: 'Receive',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReceiveMoneyScreen(),
                    ),
                  ),
                ),
                if (isAdmin)
                  _buildActionButton(
                    icon: Icons.store,
                    label: 'Admin',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CashOperationsScreen(),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Theme.of(context).primaryColor, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _TransactionList extends ConsumerWidget {
  final int memberId;
  const _TransactionList({required this.memberId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We can create a FutureProvider for transactions inside the widget or just use FutureBuilder
    // Using FutureBuilder for simplicity with the repository method
    final transactionsFuture = ref
        .watch(walletRepositoryProvider)
        .getTransactions();

    return FutureBuilder<List<TransactionModel>>(
      future: transactionsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final transactions = snapshot.data ?? [];

        if (transactions.isEmpty) {
          return const Center(child: Text('No recent transactions'));
        }

        return ListView.separated(
          itemCount: transactions.length,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final tx = transactions[index];
            // logic below...
            //   if senderId == me -> DEBIT (Red)
            //   if receiverId == me -> CREDIT (Green)
            // If Type is CASH_IN:
            //   receiverId == me -> CREDIT (Green)
            // If Type is CASH_OUT:
            //   senderId == me -> DEBIT (Red)

            bool isPositive = false;
            String displayType = tx.transactionType;

            if (tx.transactionType == 'TRANSFER') {
              if (tx.receiverId == memberId) {
                isPositive = true;
                displayType = 'Received via Transfer';
              } else {
                isPositive = false;
                displayType = 'Sent Transfer';
              }
            } else if (tx.transactionType == 'CASH_IN') {
              isPositive = true;
              displayType = 'Cash In';
            } else if (tx.transactionType == 'CASH_OUT') {
              isPositive = false;
              displayType = 'Cash Out';
            }

            final amountColor = isPositive ? Colors.green : Colors.red;
            final prefix = isPositive ? '+' : '-';
            final formattedDate = DateFormat(
              'MMM d, y h:mm a',
            ).format(tx.createdAt);

            IconData iconData;
            if (tx.transactionType == 'CASH_IN') {
              iconData = Icons.download; // or add_circle
            } else if (tx.transactionType == 'CASH_OUT') {
              iconData = Icons.upload; // or remove_circle
            } else {
              iconData = isPositive ? Icons.arrow_downward : Icons.arrow_upward;
            }

            return ListTile(
              leading: CircleAvatar(
                backgroundColor: amountColor.withOpacity(0.1),
                child: Icon(iconData, color: amountColor),
              ),
              title: Text(
                displayType,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(formattedDate),
              trailing: Text(
                '$prefix₱${tx.amount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: amountColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            );
          },
        );
      },
    );
  }
}

extension on TransactionModel {
  String get transactionType =>
      type; // Map getter if needed, model has 'type' field
}
