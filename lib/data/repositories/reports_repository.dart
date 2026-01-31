import 'base_repository.dart';

class ReportsRepository extends BaseRepository {
  ReportsRepository({super.client});

  /// Get payments with loan and member details for reporting with pagination
  Future<List<Map<String, dynamic>>> getPaymentsWithDetails({
    int page = 0,
    int limit = 20,
  }) async {
    return handleError(() async {
      final response = await client
          .from('loan_payments')
          .select('*, loans:loan_id(*, members:user_id(*))')
          .order('date', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);
      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Get total payment statistics
  Future<Map<String, dynamic>> getPaymentStats() async {
    return handleError(() async {
      final response = await client.from('loan_payments').select('amount');

      final rows = List<Map<String, dynamic>>.from(response);
      final total = rows.fold<double>(
        0,
        (sum, row) => sum + (row['amount'] as num).toDouble(),
      );

      return {'total_collected': total, 'count': rows.length};
    });
  }
}
