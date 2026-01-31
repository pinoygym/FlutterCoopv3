/// Message model for member-to-member communication
class Message {
  final String id;
  final String senderId;
  final String recipientId;
  final String subject;
  final String body;
  final DateTime? readAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Populated from joins
  final String? senderName;
  final String? recipientName;

  const Message({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.subject,
    required this.body,
    this.readAt,
    required this.createdAt,
    required this.updatedAt,
    this.senderName,
    this.recipientName,
  });

  /// Check if message is unread
  bool get isUnread => readAt == null;

  /// Get message preview (first 100 characters)
  String get preview {
    if (body.length <= 100) {
      return body;
    }
    return '${body.substring(0, 100)}...';
  }

  /// Create from JSON
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      senderId: json['sender_id'] as String,
      recipientId: json['recipient_id'] as String,
      subject: json['subject'] as String,
      body: json['body'] as String,
      readAt: json['read_at'] != null
          ? DateTime.parse(json['read_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      senderName: json['sender_name'] as String?,
      recipientName: json['recipient_name'] as String?,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'recipient_id': recipientId,
      'subject': subject,
      'body': body,
      'read_at': readAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (senderName != null) 'sender_name': senderName,
      if (recipientName != null) 'recipient_name': recipientName,
    };
  }

  /// Create copy with updated fields
  Message copyWith({
    String? id,
    String? senderId,
    String? recipientId,
    String? subject,
    String? body,
    DateTime? readAt,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? senderName,
    String? recipientName,
  }) {
    return Message(
      id: id ?? this.id,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      subject: subject ?? this.subject,
      body: body ?? this.body,
      readAt: readAt ?? this.readAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      senderName: senderName ?? this.senderName,
      recipientName: recipientName ?? this.recipientName,
    );
  }
}
