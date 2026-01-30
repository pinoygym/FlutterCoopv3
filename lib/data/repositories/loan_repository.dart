import 'base_repository.dart';

class LoanRepository extends BaseRepository {
  LoanRepository({super.client});

  Future<List<Map<String, dynamic>>> getLoans({
    int page = 0,
    int limit = 20,
    String? searchQuery,
  }) async {
    return handleError(() async {
      var query = client
          .from('loans')
          .select('*, members(*), loan_products(*)');

      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or('members.name.ilike.%$searchQuery%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      return List<Map<String, dynamic>>.from(response);
    });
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

  /// Get all loan products
  Future<List<Map<String, dynamic>>> getLoanProducts() async {
    return handleError(() async {
      final response = await client
          .from('loan_products')
          .select()
          .order('name');
      return List<Map<String, dynamic>>.from(response);
    });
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
