import 'base_repository.dart';

class LoanRepository extends BaseRepository {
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
}
