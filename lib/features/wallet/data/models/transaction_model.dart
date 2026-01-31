class TransactionModel {
  final int id;
  final int? senderId;
  final int? receiverId;
  final double amount;
  final String type; // 'TRANSFER', 'CASH_IN', 'CASH_OUT'
  final String status; // 'COMPLETED', 'FAILED', 'PENDING'
  final String? referenceNote;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    this.senderId,
    this.receiverId,
    required this.amount,
    required this.type,
    required this.status,
    this.referenceNote,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as int,
      senderId: json['sender_id'] as int?,
      receiverId: json['receiver_id'] as int?,
      amount: (json['amount'] as num).toDouble(),
      type: json['transaction_type'] as String,
      status: json['status'] as String,
      referenceNote: json['reference_note'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'amount': amount,
      'transaction_type': type,
      'status': status,
      'reference_note': referenceNote,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
