import 'base_repository.dart';

class MemberDashboardRepository extends BaseRepository {
  MemberDashboardRepository({super.client});

  /// Fetch all lands registered to the current member
  Future<List<Map<String, dynamic>>> getMemberLands() async {
    return handleError(() async {
      final user = client.auth.currentUser;
      if (user == null) return [];

      final response = await client
          .from('lands')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Fetch transaction history for the current member
  Future<List<Map<String, dynamic>>> getMemberTransactions({
    int limit = 20,
  }) async {
    return handleError(() async {
      final user = client.auth.currentUser;
      if (user == null) return [];

      final response = await client
          .from('member_transactions')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Fetch current member profile
  Future<Map<String, dynamic>?> getCurrentMemberProfile() async {
    return handleError(() async {
      final user = client.auth.currentUser;
      if (user == null) return null;

      final response = await client
          .from('members')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      return response;
    });
  }

  /// Stream transactions for real-time updates
  Stream<List<Map<String, dynamic>>> streamTransactions() {
    final user = client.auth.currentUser;
    if (user == null) return Stream.value([]);

    return client
        .from('member_transactions')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => List<Map<String, dynamic>>.from(data));
  }

  /// Search members by name
  Future<List<Map<String, dynamic>>> searchMembers(String query) async {
    return handleError(() async {
      final response = await client
          .from('members')
          .select('id, user_id, name, email, role, profile_image')
          .ilike('name', '%$query%')
          .limit(10);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Transfer funds to another member
  Future<Map<String, dynamic>> transferFunds({
    required String recipientUserId,
    required double amount,
    String? description,
  }) async {
    return handleError(() async {
      final response = await client.rpc(
        'transfer_funds',
        params: {
          'recipient_id': recipientUserId,
          'amount': amount,
          'description': description ?? 'Fund Transfer',
        },
      );
      return Map<String, dynamic>.from(response);
    });
  }

  /// Fetch projects the member is leading or participating in
  Future<List<Map<String, dynamic>>> getMemberProjects() async {
    return handleError(() async {
      final user = client.auth.currentUser;
      if (user == null) return [];

      final response = await client
          .from('projects')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Fetch loans applied for by the member
  Future<List<Map<String, dynamic>>> getMemberLoans() async {
    return handleError(() async {
      final user = client.auth.currentUser;
      if (user == null) return [];

      final response = await client
          .from('loans')
          .select('*, loan_products(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Update member profile
  Future<void> updateMemberProfile({
    required String memberId,
    required String bio,
    required List<String> skills,
    String? profileImage,
  }) async {
    return handleError(() async {
      await client
          .from('members')
          .update({'bio': bio, 'skills': skills, 'profile_image': profileImage})
          .eq('id', memberId);
    });
  }
}
