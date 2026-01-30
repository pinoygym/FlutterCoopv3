import 'base_repository.dart';

class ReportsRepository extends BaseRepository {
  ReportsRepository({super.client});

  /// Get all payments with loan and member details for reporting
  Future<List<Map<String, dynamic>>> getAllPaymentsWithDetails() async {
    return handleError(() async {
      final response = await client
          .from('payments')
          .select('*, loans:loan_id(*, members:member_id(*))')
          .order('date', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    });
  }
}
