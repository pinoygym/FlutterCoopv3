import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/data_providers.dart';

class CollectionReportScreen extends ConsumerStatefulWidget {
  const CollectionReportScreen({super.key});

  @override
  ConsumerState<CollectionReportScreen> createState() =>
      _CollectionReportScreenState();
}

class _CollectionReportScreenState
    extends ConsumerState<CollectionReportScreen> {
  final List<Map<String, dynamic>> _loans = [];
  final ScrollController _scrollController = ScrollController();

  int _page = 0;
  final int _limit = 20;
  bool _isLoading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _fetchLoans();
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
        status: 'ACTIVE',
      );

      if (mounted) {
        setState(() {
          _loans.addAll(newLoans);
          _isLoading = false;
          _hasMore = newLoans.length == _limit;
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
      appBar: AppBar(title: const Text('Collection Report')),
      body: RefreshIndicator(
        onRefresh: () => _fetchLoans(refresh: true),
        child: _loans.isEmpty && _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _loans.isEmpty
            ? const Center(child: Text('No active loans for collection.'))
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
                  final amount = (loan['amount'] ?? 0) as num;

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: ListTile(
                      title: Text(
                        '${member['name']}',
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        'Due: PHP ${amount.toStringAsFixed(2)}',
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.check_circle_outline),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
