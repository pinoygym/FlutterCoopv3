import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';
import 'package:intl/intl.dart';

class PaymentReportScreen extends ConsumerStatefulWidget {
  const PaymentReportScreen({super.key});

  @override
  ConsumerState<PaymentReportScreen> createState() =>
      _PaymentReportScreenState();
}

class _PaymentReportScreenState extends ConsumerState<PaymentReportScreen> {
  final List<Map<String, dynamic>> _payments = [];
  final ScrollController _scrollController = ScrollController();

  int _page = 0;
  final int _limit = 20;
  bool _isLoading = false;
  bool _hasMore = true;
  double _totalCollected = 0;
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _fetchPayments();
    }
  }

  Future<void> _fetchData() async {
    await Future.wait([_fetchStats(), _fetchPayments(refresh: true)]);
  }

  Future<void> _fetchStats() async {
    try {
      final stats = await ref.read(reportsRepositoryProvider).getPaymentStats();
      if (mounted) {
        setState(() {
          _totalCollected = (stats['total_collected'] as num).toDouble();
          _isLoadingStats = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingStats = false);
    }
  }

  Future<void> _fetchPayments({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      setState(() {
        _page = 0;
        _payments.clear();
        _hasMore = true;
      });
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(reportsRepositoryProvider);
      final newPayments = await repository.getPaymentsWithDetails(
        page: _page,
        limit: _limit,
      );

      if (mounted) {
        setState(() {
          _payments.addAll(newPayments);
          _isLoading = false;
          _hasMore = newPayments.length == _limit;
          _page++;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payment Report')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            color: Colors.blue.shade100,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Collected',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  _isLoadingStats
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          'PHP ${_totalCollected.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchData,
              child: _payments.isEmpty && _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _payments.isEmpty
                  ? const Center(child: Text('No payments recorded.'))
                  : ListView.builder(
                      controller: _scrollController,
                      itemCount: _payments.length + (_hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == _payments.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final payment = _payments[index];
                        final loan = payment['loans'] ?? {};
                        final member = loan['members'] ?? {'name': 'Unknown'};
                        final dateStr = payment['date'];
                        final date = dateStr != null
                            ? DateTime.tryParse(dateStr)
                            : DateTime.now();

                        return ListTile(
                          title: Text('PHP ${payment['amount']}'),
                          subtitle: Text(
                            '${member['name']} - ${DateFormat('yyyy-MM-dd HH:mm').format(date!)}',
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
