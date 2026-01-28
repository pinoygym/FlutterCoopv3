import 'package:drift/drift.dart';
import 'package:loan_management_system/database/schema.dart';

/// Test fixtures for creating sample data

class TestFixtures {
  /// Creates a sample member
  static MembersCompanion createMember({
    String name = 'John Doe',
    String? email = 'john@example.com',
    String? phone = '09171234567',
    String role = 'MEMBER',
    String status = 'ACTIVE',
    double walletBalance = 1000.0,
    double shareCapital = 5000.0,
    double savingsBalance = 2000.0,
  }) {
    return MembersCompanion.insert(
      name: name,
      email: Value(email),
      phone: Value(phone),
      role: Value(role),
      status: Value(status),
      walletBalance: Value(walletBalance),
      shareCapital: Value(shareCapital),
      savingsBalance: Value(savingsBalance),
    );
  }

  /// Creates multiple sample members
  static List<MembersCompanion> createMembers(int count) {
    return List.generate(count, (index) {
      return createMember(
        name: 'Member ${index + 1}',
        email: 'member${index + 1}@example.com',
        phone: '0917123456${index}',
        walletBalance: 1000.0 + (index * 100),
      );
    });
  }

  /// Creates a sample loan product
  static LoanProductsCompanion createLoanProduct({
    String name = 'Personal Loan',
    double interestRate = 10.0,
    int durationDays = 30,
  }) {
    return LoanProductsCompanion.insert(
      name: name,
      interestRate: interestRate,
      durationDays: durationDays,
    );
  }

  /// Creates multiple loan products
  static List<LoanProductsCompanion> createLoanProducts() {
    return [
      createLoanProduct(name: 'Personal Loan', interestRate: 10.0, durationDays: 30),
      createLoanProduct(name: 'Business Loan', interestRate: 12.0, durationDays: 60),
      createLoanProduct(name: 'Emergency Loan', interestRate: 8.0, durationDays: 15),
    ];
  }

  /// Creates a sample loan
  static LoansCompanion createLoan({
    required int memberId,
    required int productId,
    double amount = 5000.0,
    String status = 'PENDING',
    DateTime? disbursedDate,
    DateTime? dueDate,
  }) {
    return LoansCompanion.insert(
      memberId: memberId,
      productId: productId,
      amount: amount,
      status: Value(status),
      disbursedDate: Value(disbursedDate),
      dueDate: Value(dueDate),
    );
  }

  /// Creates a sample payment
  static PaymentsCompanion createPayment({
    required int loanId,
    double amount = 500.0,
    String? reference,
  }) {
    return PaymentsCompanion.insert(
      loanId: loanId,
      amount: amount,
      reference: Value(reference ?? 'TEST-${DateTime.now().millisecondsSinceEpoch}'),
    );
  }

  /// Creates a sample project
  static ProjectsCompanion createProject({
    String title = 'Sample Project',
    String description = 'This is a test project',
    required int leaderId,
    String status = 'PLANNED',
    double progress = 0.0,
  }) {
    return ProjectsCompanion.insert(
      title: title,
      description: description,
      leaderId: leaderId,
      status: Value(status),
      progress: Value(progress),
    );
  }

  /// Creates a sample task
  static TasksCompanion createTask({
    required int projectId,
    String title = 'Sample Task',
    int? assigneeId,
    String status = 'TODO',
    int points = 5,
  }) {
    return TasksCompanion.insert(
      projectId: projectId,
      title: title,
      assigneeId: Value(assigneeId),
      status: Value(status),
      points: Value(points),
    );
  }

  /// Creates a sample proposal
  static ProposalsCompanion createProposal({
    int? projectId,
    String title = 'Sample Proposal',
    String description = 'This is a test proposal',
    required int authorId,
    String status = 'OPEN',
  }) {
    return ProposalsCompanion.insert(
      projectId: Value(projectId),
      title: title,
      description: description,
      authorId: authorId,
      status: Value(status),
    );
  }

  /// Sets up a complete test scenario with members, loans, and payments
  static Future<Map<String, dynamic>> setupCompleteScenario(AppDatabase db) async {
    // Create members
    final member1Id = await db.into(db.members).insert(
      createMember(name: 'Alice Johnson', email: 'alice@example.com'),
    );
    final member2Id = await db.into(db.members).insert(
      createMember(name: 'Bob Smith', email: 'bob@example.com'),
    );

    // Create loan products
    final productId = await db.into(db.loanProducts).insert(
      createLoanProduct(name: 'Personal Loan', interestRate: 10.0),
    );

    // Create loans
    final loan1Id = await db.into(db.loans).insert(
      createLoan(memberId: member1Id, productId: productId, amount: 5000.0, status: 'ACTIVE'),
    );
    final loan2Id = await db.into(db.loans).insert(
      createLoan(memberId: member2Id, productId: productId, amount: 3000.0, status: 'PENDING'),
    );

    // Create payments
    final payment1Id = await db.into(db.payments).insert(
      createPayment(loanId: loan1Id, amount: 1000.0),
    );

    // Create project
    final projectId = await db.into(db.projects).insert(
      createProject(title: 'Community Garden', leaderId: member1Id),
    );

    // Create task
    final taskId = await db.into(db.tasks).insert(
      createTask(projectId: projectId, title: 'Prepare soil', assigneeId: member2Id),
    );

    // Create proposal
    final proposalId = await db.into(db.proposals).insert(
      createProposal(title: 'New Playground', authorId: member1Id),
    );

    return {
      'member1Id': member1Id,
      'member2Id': member2Id,
      'productId': productId,
      'loan1Id': loan1Id,
      'loan2Id': loan2Id,
      'payment1Id': payment1Id,
      'projectId': projectId,
      'taskId': taskId,
      'proposalId': proposalId,
    };
  }
}
