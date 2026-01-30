import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase service singleton for database operations
class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  // Members operations
  static Future<List<Map<String, dynamic>>> getMembers() async {
    final response = await client
        .from('members')
        .select()
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<Map<String, dynamic>> getMember(int id) async {
    final response = await client
        .from('members')
        .select()
        .eq('id', id)
        .single();
    return response;
  }

  static Future<Map<String, dynamic>> createMember(
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('members')
        .insert(data)
        .select()
        .single();
    return response;
  }

  static Future<Map<String, dynamic>> updateMember(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('members')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return response;
  }

  static Future<void> deleteMember(int id) async {
    await client.from('members').delete().eq('id', id);
  }

  // Loans operations
  static Future<List<Map<String, dynamic>>> getLoans() async {
    final response = await client
        .from('loans')
        .select('*, members(*), loan_products(*)')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<Map<String, dynamic>> getLoan(int id) async {
    final response = await client
        .from('loans')
        .select('*, members(*), loan_products(*)')
        .eq('id', id)
        .single();
    return response;
  }

  static Future<Map<String, dynamic>> createLoan(
    Map<String, dynamic> data,
  ) async {
    final response = await client.from('loans').insert(data).select().single();
    return response;
  }

  static Future<Map<String, dynamic>> updateLoan(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('loans')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return response;
  }

  static Future<void> deleteLoan(int id) async {
    await client.from('loans').delete().eq('id', id);
  }

  // Loan Products operations
  static Future<List<Map<String, dynamic>>> getLoanProducts() async {
    final response = await client.from('loan_products').select().order('name');
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<Map<String, dynamic>> createLoanProduct(
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('loan_products')
        .insert(data)
        .select()
        .single();
    return response;
  }

  // Payments operations
  static Future<List<Map<String, dynamic>>> getPayments(int loanId) async {
    final response = await client
        .from('payments')
        .select()
        .eq('loan_id', loanId)
        .order('date', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<Map<String, dynamic>> createPayment(
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('payments')
        .insert(data)
        .select()
        .single();
    return response;
  }

  // Projects operations
  static Future<List<Map<String, dynamic>>> getProjects() async {
    final response = await client
        .from('projects')
        .select('*, members!projects_leader_id_fkey(*)')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<Map<String, dynamic>> createProject(
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('projects')
        .insert(data)
        .select()
        .single();
    return response;
  }

  static Future<Map<String, dynamic>> updateProject(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('projects')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return response;
  }

  static Future<void> deleteProject(int id) async {
    await client.from('projects').delete().eq('id', id);
  }

  // Tasks operations
  static Future<List<Map<String, dynamic>>> getTasks(int projectId) async {
    final response = await client
        .from('tasks')
        .select('*, members(*)')
        .eq('project_id', projectId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<Map<String, dynamic>> createTask(
    Map<String, dynamic> data,
  ) async {
    final response = await client.from('tasks').insert(data).select().single();
    return response;
  }

  static Future<Map<String, dynamic>> updateTask(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('tasks')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return response;
  }

  // Proposals operations
  static Future<List<Map<String, dynamic>>> getProposals() async {
    final response = await client
        .from('proposals')
        .select('*, members!proposals_author_id_fkey(*)')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  static Future<Map<String, dynamic>> createProposal(
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('proposals')
        .insert(data)
        .select()
        .single();
    return response;
  }

  static Future<Map<String, dynamic>> updateProposal(
    int id,
    Map<String, dynamic> data,
  ) async {
    final response = await client
        .from('proposals')
        .update(data)
        .eq('id', id)
        .select()
        .single();
    return response;
  }

  static Future<void> deleteProposal(int id) async {
    await client.from('proposals').delete().eq('id', id);
  }

  // Dashboard statistics
  static Future<Map<String, dynamic>> getDashboardStats() async {
    final membersResponse = await client
        .from('members')
        .select()
        .count(CountOption.exact);
    final loansResponse = await client.from('loans').select();
    final projectsResponse = await client
        .from('projects')
        .select()
        .count(CountOption.exact);

    final membersCount = membersResponse.count;
    final projectsCount = projectsResponse.count;

    // Calculate total loan amounts
    double totalDisbursed = 0;
    double totalOutstanding = 0;
    int loansCount = 0;

    if (loansResponse.isNotEmpty) {
      final loans = loansResponse;
      loansCount = loans.length;
      for (var loan in loans) {
        final amount = (loan['amount'] as num?)?.toDouble() ?? 0;
        if (loan['status'] == 'ACTIVE' || loan['status'] == 'APPROVED') {
          totalDisbursed += amount;
          totalOutstanding += amount;
        }
      }
    }

    return {
      'totalMembers': membersCount,
      'totalLoans': loansCount,
      'totalProjects': projectsCount,
      'totalDisbursed': totalDisbursed,
      'totalOutstanding': totalOutstanding,
    };
  }

  // Real-time Streams
  static Stream<List<Map<String, dynamic>>> getMembersStream() {
    return client
        .from('members')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  static Stream<List<Map<String, dynamic>>> getProjectsStream() {
    return client
        .from('projects')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  static Stream<List<Map<String, dynamic>>> getTasksStream(int projectId) {
    return client
        .from('tasks')
        .stream(primaryKey: ['id'])
        .eq('project_id', projectId)
        .order('created_at', ascending: false);
  }

  static Stream<List<Map<String, dynamic>>> getProposalsStream() {
    return client
        .from('proposals')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false);
  }

  static Stream<List<Map<String, dynamic>>> getPaymentsStream(int loanId) {
    return client
        .from('payments')
        .stream(primaryKey: ['id'])
        .eq('loan_id', loanId)
        .order('date', ascending: false);
  }

  // Reports
  static Future<List<Map<String, dynamic>>> getAllPaymentsWithDetails() async {
    final response = await client
        .from('payments')
        .select('*, loans:loan_id(*, members:member_id(*))')
        .order('date', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }
}
