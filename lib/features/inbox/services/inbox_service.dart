import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message.dart';
import '../models/notification.dart';

/// Service for managing inbox messages and notifications
class InboxService {
  final SupabaseClient _supabase;

  InboxService({SupabaseClient? client})
    : _supabase = client ?? Supabase.instance.client;

  // ============================================
  // MESSAGES
  // ============================================

  /// Get messages for current user (paginated)
  Future<List<Message>> getMessages({
    int limit = 50,
    int offset = 0,
    bool unreadOnly = false,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Get current member ID
      final memberResponse = await _supabase
          .from('members')
          .select('id')
          .eq('user_id', currentUser.id)
          .single();

      final memberId = memberResponse['id'] as String;

      var query = _supabase
          .from('messages')
          .select('''
            *,
            sender:sender_id(name),
            recipient:recipient_id(name)
          ''')
          .or('sender_id.eq.$memberId,recipient_id.eq.$memberId')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;

      var messages = (response as List).map((json) {
        // Extract sender and recipient names from nested objects
        final senderName = json['sender']?['name'] as String?;
        final recipientName = json['recipient']?['name'] as String?;

        return Message.fromJson({
          ...json,
          'sender_name': senderName,
          'recipient_name': recipientName,
        });
      }).toList();

      // Filter unread on client side if needed
      if (unreadOnly) {
        messages = messages
            .where((m) => m.isUnread && m.recipientId == memberId)
            .toList();
      }

      return messages;
    } catch (e) {
      throw Exception('Failed to fetch messages: $e');
    }
  }

  /// Get unread message count
  Future<int> getUnreadMessageCount() async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        return 0;
      }

      final memberResponse = await _supabase
          .from('members')
          .select('id')
          .eq('user_id', currentUser.id)
          .single();

      final memberId = memberResponse['id'] as String;

      final response = await _supabase
          .from('messages')
          .select('id')
          .eq('recipient_id', memberId);

      // Filter unread on client side
      final messages = (response as List)
          .map((json) => Message.fromJson(json))
          .toList();
      return messages.where((m) => m.isUnread).length;
    } catch (e) {
      return 0;
    }
  }

  /// Send a message
  Future<Message> sendMessage({
    required String recipientId,
    required String subject,
    required String body,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final memberResponse = await _supabase
          .from('members')
          .select('id')
          .eq('user_id', currentUser.id)
          .single();

      final senderId = memberResponse['id'] as String;

      final response = await _supabase
          .from('messages')
          .insert({
            'sender_id': senderId,
            'recipient_id': recipientId,
            'subject': subject,
            'body': body,
          })
          .select()
          .single();

      return Message.fromJson(response);
    } catch (e) {
      throw Exception('Failed to send message: $e');
    }
  }

  /// Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    try {
      await _supabase
          .from('messages')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('id', messageId);
    } catch (e) {
      throw Exception('Failed to mark message as read: $e');
    }
  }

  /// Delete a message
  Future<void> deleteMessage(String messageId) async {
    try {
      await _supabase.from('messages').delete().eq('id', messageId);
    } catch (e) {
      throw Exception('Failed to delete message: $e');
    }
  }

  /// Subscribe to new messages
  RealtimeChannel subscribeToMessages(void Function(Message) onMessage) {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }

    return _supabase
        .channel('messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            final message = Message.fromJson(payload.newRecord);
            onMessage(message);
          },
        )
        .subscribe();
  }

  // ============================================
  // NOTIFICATIONS
  // ============================================

  /// Get notifications for current user (paginated)
  Future<List<AppNotification>> getNotifications({
    int limit = 50,
    int offset = 0,
    bool unreadOnly = false,
  }) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      var query = _supabase
          .from('notifications')
          .select()
          .eq('user_id', currentUser.id)
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      final response = await query;

      var notifications = (response as List)
          .map((json) => AppNotification.fromJson(json))
          .toList();

      // Filter unread on client side if needed
      if (unreadOnly) {
        notifications = notifications.where((n) => n.isUnread).toList();
      }

      return notifications;
    } catch (e) {
      throw Exception('Failed to fetch notifications: $e');
    }
  }

  /// Get unread notification count
  Future<int> getUnreadNotificationCount() async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        return 0;
      }

      final response = await _supabase
          .from('notifications')
          .select('id')
          .eq('user_id', currentUser.id);

      // Filter unread on client side
      final notifications = (response as List)
          .map((json) => AppNotification.fromJson(json))
          .toList();
      return notifications.where((n) => n.isUnread).length;
    } catch (e) {
      return 0;
    }
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('id', notificationId);
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _supabase.from('notifications').delete().eq('id', notificationId);
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }

  /// Subscribe to new notifications
  RealtimeChannel subscribeToNotifications(
    void Function(AppNotification) onNotification,
  ) {
    final currentUser = _supabase.auth.currentUser;
    if (currentUser == null) {
      throw Exception('User not authenticated');
    }

    return _supabase
        .channel('notifications')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: currentUser.id,
          ),
          callback: (payload) {
            final notification = AppNotification.fromJson(payload.newRecord);
            onNotification(notification);
          },
        )
        .subscribe();
  }

  /// Get total unread count (messages + notifications)
  Future<int> getTotalUnreadCount() async {
    final messageCount = await getUnreadMessageCount();
    final notificationCount = await getUnreadNotificationCount();
    return messageCount + notificationCount;
  }

  /// Stream of the total unread count
  Stream<int> getUnreadCountStream() {
    final controller = StreamController<int>();

    // Initial value
    getTotalUnreadCount().then((count) {
      if (!controller.isClosed) controller.add(count);
    });

    // Listen to changes in both tables
    final subscription1 = _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .listen((_) async {
          final count = await getTotalUnreadCount();
          if (!controller.isClosed) controller.add(count);
        });

    final subscription2 = _supabase
        .from('notifications')
        .stream(primaryKey: ['id'])
        .listen((_) async {
          final count = await getTotalUnreadCount();
          if (!controller.isClosed) controller.add(count);
        });

    controller.onCancel = () {
      subscription1.cancel();
      subscription2.cancel();
      if (!controller.isClosed) controller.close();
    };

    return controller.stream;
  }
}
