import 'base_repository.dart';
import '../../logic/cache_service.dart';

class LoanRepository extends BaseRepository {
  final _cache = CacheService();
  LoanRepository({super.client});

  static const String _loansCacheKey = 'loans_list_';
  static const String _loanProductsCacheKey = 'loan_products';

  Future<List<Map<String, dynamic>>> getLoans({
    int page = 0,
    int limit = 20,
    String? searchQuery,
    String? status,
  }) async {
    final cacheKey =
        '${_loansCacheKey}page_${page}_limit_${limit}_status_$status';
    try {
      var query = client
          .from('loans')
          .select('*, members(*), loan_products(*)');

      if (status != null) {
        query = query.eq('status', status);
      }

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or('members.name.ilike.%$searchQuery%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);

      // Only cache if not searching, to keep cache simple and focused on main list
      if (searchQuery == null || searchQuery.isEmpty) {
        await _cache.save(cacheKey, data);
      }
      return data;
    } catch (e) {
      if (searchQuery == null || searchQuery.isEmpty) {
        final cached = await _cache.get(cacheKey);
        if (cached != null) return List<Map<String, dynamic>>.from(cached);
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getLoanById(int id) async {
    return handleError(() async {
      final response = await client
          .from('loans')
          .select('*, members(*), loan_products(*), loan_payments(*)')
          .eq('id', id)
          .single();
      return response;
    });
  }

  Future<void> createLoan(Map<String, dynamic> loan) async {
    return handleError(() async {
      await client.from('loans').insert(loan);
    });
  }

  Future<void> updateLoan(int id, Map<String, dynamic> loan) async {
    return handleError(() async {
      await client.from('loans').update(loan).eq('id', id);
    });
  }

  Future<void> updateLoanStatus(int id, String status) async {
    return handleError(() async {
      await client.from('loans').update({'status': status}).eq('id', id);
    });
  }

  Future<void> recordPayment(Map<String, dynamic> payment) async {
    return handleError(() async {
      await client.from('loan_payments').insert(payment);
    });
  }

  /// Get loan products with pagination
  Future<List<Map<String, dynamic>>> getLoanProducts({
    int page = 0,
    int limit = 20,
  }) async {
    final cacheKey = '${_loanProductsCacheKey}_page_${page}_limit_$limit';
    try {
      final response = await client
          .from('loan_products')
          .select()
          .order('name')
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);
      await _cache.save(cacheKey, data);
      return data;
    } catch (e) {
      final cached = await _cache.get(cacheKey);
      if (cached != null) return List<Map<String, dynamic>>.from(cached);
      rethrow;
    }
  }

  /// Create a new loan product
  Future<void> createLoanProduct(Map<String, dynamic> product) async {
    return handleError(() async {
      await client.from('loan_products').insert(product);
    });
  }

  /// Get payments for a specific loan
  Future<List<Map<String, dynamic>>> getPaymentsForLoan(int loanId) async {
    return handleError(() async {
      final response = await client
          .from('loan_payments')
          .select()
          .eq('loan_id', loanId)
          .order('date', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    });
  }
}
