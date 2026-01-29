import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class MemberService {
  final _supabase = Supabase.instance.client;

  /// Fetch all lands registered to the current member
  Future<List<Map<String, dynamic>>> getMemberLands() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('lands')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching member lands: $e');
      return [];
    }
  }

  /// Fetch transaction history for the current member
  Future<List<Map<String, dynamic>>> getMemberTransactions({
    int limit = 20,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('member_transactions')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(limit);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching member transactions: $e');
      return [];
    }
  }

  /// Fetch projects the member is leading or participating in
  Future<List<Map<String, dynamic>>> getMemberProjects() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('projects')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching member projects: $e');
      return [];
    }
  }

  /// Fetch loans applied for by the member
  Future<List<Map<String, dynamic>>> getMemberLoans() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('loans')
          .select('*, loan_products(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error fetching member loans: $e');
      return [];
    }
  }

  /// Stream transactions for real-time updates
  Stream<List<Map<String, dynamic>>> streamTransactions() {
    final user = _supabase.auth.currentUser;
    if (user == null) return Stream.value([]);

    return _supabase
        .from('member_transactions')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => List<Map<String, dynamic>>.from(data));
  }

  /// Search members by name
  Future<List<Map<String, dynamic>>> searchMembers(String query) async {
    try {
      final response = await _supabase
          .from('members')
          .select('id, user_id, name, email, role, profile_image')
          .ilike('name', '%$query%')
          .limit(10);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('Error searching members: $e');
      return [];
    }
  }

  /// Transfer funds to another member
  Future<Map<String, dynamic>> transferFunds({
    required String recipientUserId,
    required double amount,
    String? description,
  }) async {
    try {
      final response = await _supabase.rpc(
        'transfer_funds',
        params: {
          'recipient_id': recipientUserId,
          'amount': amount,
          'description': description ?? 'Fund Transfer',
        },
      );
      return Map<String, dynamic>.from(response);
    } catch (e) {
      debugPrint('Error transferring funds: $e');
      return {
        'success': false,
        'message': 'Failed to process transfer: ${e.toString()}',
      };
    }
  }
}
