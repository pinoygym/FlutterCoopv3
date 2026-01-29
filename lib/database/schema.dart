// Temporary stub file for backward compatibility
// This file prevents compilation errors in screens that haven't been migrated yet
// TODO: Remove this file once all screens are migrated to Supabase

import 'package:drift/drift.dart';

// Stub class to prevent compilation errors
class AppDatabase {
  AppDatabase();
  
  Future<void> close() async {
    // Stub method
  }
}

// Stub table classes (empty implementations)
class Member {
  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String role;
  final String status;
  final String? bio;
  final String? skills;
  final double walletBalance;
  final double shareCapital;
  final double savingsBalance;
  final String? profileImage;
  final String? address;
  final DateTime createdAt;

  Member({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    required this.role,
    required this.status,
    this.bio,
    this.skills,
    required this.walletBalance,
    required this.shareCapital,
    required this.savingsBalance,
    this.profileImage,
    this.address,
    required this.createdAt,
  });
}

class Loan {
  final int id;
  final int memberId;
  final int productId;
  final double amount;
  final String status;
  final DateTime? disbursedDate;
  final DateTime? dueDate;
  final DateTime createdAt;

  Loan({
    required this.id,
    required this.memberId,
    required this.productId,
    required this.amount,
    required this.status,
    this.disbursedDate,
    this.dueDate,
    required this.createdAt,
  });
}

class LoanProduct {
  final int id;
  final String name;
  final double interestRate;
  final int durationDays;
  final DateTime createdAt;

  LoanProduct({
    required this.id,
    required this.name,
    required this.interestRate,
    required this.durationDays,
    required this.createdAt,
  });
}

class Payment {
  final int id;
  final int loanId;
  final double amount;
  final DateTime date;
  final String? reference;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.loanId,
    required this.amount,
    required this.date,
    this.reference,
    required this.createdAt,
  });
}

class Project {
  final int id;
  final String title;
  final String description;
  final String status;
  final double progress;
  final String? dueDate;
  final int leaderId;
  final DateTime createdAt;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.progress,
    this.dueDate,
    required this.leaderId,
    required this.createdAt,
  });
}

class Task {
  final int id;
  final int projectId;
  final String title;
  final int? assigneeId;
  final String status;
  final int points;
  final DateTime createdAt;

  Task({
    required this.id,
    required this.projectId,
    required this.title,
    this.assigneeId,
    required this.status,
    required this.points,
    required this.createdAt,
  });
}

class Proposal {
  final int id;
  final int? projectId;
  final String title;
  final String description;
  final int authorId;
  final String status;
  final DateTime createdAt;

  Proposal({
    required this.id,
    this.projectId,
    required this.title,
    required this.description,
    required this.authorId,
    required this.status,
    required this.createdAt,
  });
}
