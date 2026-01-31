import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction_model.dart';

class WalletRepository {
  final SupabaseClient _client;

  WalletRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  Future<List<TransactionModel>> getTransactions() async {
    final response = await _client
        .from('transactions')
        .select()
        .order('created_at', ascending: false);

    return (response as List).map((e) => TransactionModel.fromJson(e)).toList();
  }

  Future<Map<String, dynamic>?> findMemberByPhone(String phone) async {
    final response = await _client
        .from('members')
        .select()
        .eq('phone', phone)
        .maybeSingle();

    return response;
  }

  Future<Map<String, dynamic>?> findMemberByQrCode(String qrCode) async {
    // Basic validation: check if numeric (ID)
    // If QR code format changes (e.g. JSON), update this logic.
    final id = int.tryParse(qrCode);
    if (id == null) return null;

    final response = await _client
        .from('members')
        .select()
        .eq('id', id)
        .maybeSingle();

    return response;
  }

  Future<Map<String, dynamic>?> findMemberById(int id) async {
    final response = await _client
        .from('members')
        .select()
        .eq('id', id)
        .maybeSingle();

    return response;
  }

  Future<void> sendMoney({
    required int receiverId,
    required double amount,
    String? note,
  }) async {
    final response = await _client.rpc(
      'transfer_funds',
      params: {'p_receiver_id': receiverId, 'p_amount': amount, 'p_note': note},
    );

    // Check for success in JSON response
    final res = response as Map<String, dynamic>;
    if (res['success'] != true) {
      throw Exception(res['message'] ?? 'Transfer failed');
    }
  }

  Future<void> cashIn({
    required int memberId,
    required double amount,
    String? note,
  }) async {
    final response = await _client.rpc(
      'process_cash_in',
      params: {'p_member_id': memberId, 'p_amount': amount, 'p_note': note},
    );

    final res = response as Map<String, dynamic>;
    if (res['success'] != true) {
      throw Exception(res['message'] ?? 'Cash In failed');
    }
  }

  Future<void> cashOut({
    required int memberId,
    required double amount,
    String? note,
  }) async {
    final response = await _client.rpc(
      'process_cash_out',
      params: {'p_member_id': memberId, 'p_amount': amount, 'p_note': note},
    );

    final res = response as Map<String, dynamic>;
    if (res['success'] != true) {
      throw Exception(res['message'] ?? 'Cash Out failed');
    }
  }
}
