import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'loan_detail_screen.dart';
import 'create_loan_screen.dart';
import 'package:intl/intl.dart';
import '../../providers/data_providers.dart';

class LoanListScreen extends ConsumerStatefulWidget {
  const LoanListScreen({super.key});

  @override
  ConsumerState<LoanListScreen> createState() => _LoanListScreenState();
}

class _LoanListScreenState extends ConsumerState<LoanListScreen> {
  final List<Map<String, dynamic>> _loans = [];
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  int _page = 0;
  final int _limit = 20;
  bool _isLoading = false;
  bool _hasMore = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _fetchLoans();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _fetchLoans();
    }
  }

  Future<void> _fetchLoans({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      setState(() {
        _page = 0;
        _loans.clear();
        _hasMore = true;
      });
    }

    setState(() => _isLoading = true);

    try {
      final repository = ref.read(loanRepositoryProvider);
      final newLoans = await repository.getLoans(
        page: _page,
        limit: _limit,
        searchQuery: _searchQuery,
      );

      setState(() {
        _loans.addAll(newLoans);
        _isLoading = false;
        _hasMore = newLoans.length == _limit;
        _page++;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
    });
    _fetchLoans(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loans'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by member name...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey.withValues(alpha: 0.1),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              onChanged: _onSearch,
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateLoanScreen()),
          );
          if (result == true && mounted) {
            _fetchLoans(refresh: true);
          }
        },
        label: const Text('Apply Loan'),
        icon: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () => _fetchLoans(refresh: true),
        child: _loans.isEmpty && _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loans.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.monetization_on_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No loans found',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                controller: _scrollController,
                itemCount: _loans.length + (_hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == _loans.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final loan = _loans[index];
                  final member = loan['members'] ?? {'name': 'Unknown'};
                  final product = loan['loan_products'] ?? {'name': 'Loan'};
                  final amount = (loan['amount'] as num?)?.toDouble() ?? 0.0;
                  final status = loan['status'] ?? 'PENDING';
                  final createdAt = loan['created_at'] != null
                      ? DateTime.tryParse(loan['created_at'])
                      : null;

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Text(member['name'] ?? 'Unknown Member'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${product['name']} - PHP ${amount.toStringAsFixed(2)}',
                          ),
                          if (createdAt != null)
                            Text(
                              DateFormat('MMM dd, yyyy').format(createdAt),
                              style: const TextStyle(fontSize: 12),
                            ),
                        ],
                      ),
                      trailing: _StatusChip(status: status),
                      onTap: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                LoanDetailScreen(loanId: loan['id']),
                          ),
                        );
                        if (result == true && mounted) {
                          _fetchLoans(refresh: true);
                        }
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'ACTIVE':
        color = Colors.green;
        break;
      case 'PAID':
        color = Colors.blue;
        break;
      case 'APPROVED':
        color = Colors.orange;
        break;
      case 'REJECTED':
        color = Colors.red;
        break;
      case 'PENDING':
        color = Colors.amber;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
