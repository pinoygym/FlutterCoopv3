import 'base_repository.dart';

class InboxRepository extends BaseRepository {
  InboxRepository({super.client});

  /// Get messages for current user
  Future<List<Map<String, dynamic>>> getMessages({
    int limit = 50,
    int offset = 0,
  }) async {
    return handleError(() async {
      final currentUser = client.auth.currentUser;
      if (currentUser == null) throw Exception('User not authenticated');

      // Get current member ID
      final memberResponse = await client
          .from('members')
          .select('id')
          .eq('user_id', currentUser.id)
          .single();

      final memberId = memberResponse['id'];

      final response = await client
          .from('messages')
          .select('*, sender:sender_id(name), recipient:recipient_id(name)')
          .or('sender_id.eq.$memberId,recipient_id.eq.$memberId')
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Get unread message count
  Future<int> getUnreadMessageCount() async {
    return handleError(() async {
      final currentUser = client.auth.currentUser;
      if (currentUser == null) return 0;

      final memberResponse = await client
          .from('members')
          .select('id')
          .eq('user_id', currentUser.id)
          .single();

      final memberId = memberResponse['id'];

      final response = await client
          .from('messages')
          .select('id')
          .eq('recipient_id', memberId)
          .isFilter('read_at', null);

      return (response as List).length;
    });
  }

  /// Get unread notifications
  Future<List<Map<String, dynamic>>> getNotifications() async {
    return handleError(() async {
      final currentUser = client.auth.currentUser;
      if (currentUser == null) return [];

      final response = await client
          .from('notifications')
          .select()
          .eq('user_id', currentUser.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    });
  }

  /// Get unread notification count
  Future<int> getUnreadNotificationCount() async {
    return handleError(() async {
      final currentUser = client.auth.currentUser;
      if (currentUser == null) return 0;

      final response = await client
          .from('notifications')
          .select('id')
          .eq('user_id', currentUser.id)
          .isFilter('read_at', null);

      return (response as List).length;
    });
  }

  /// Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    return handleError(() async {
      await client
          .from('messages')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('id', messageId);
    });
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    return handleError(() async {
      await client
          .from('notifications')
          .update({'read_at': DateTime.now().toIso8601String()})
          .eq('id', notificationId);
    });
  }

  /// Delete a message
  Future<void> deleteMessage(String messageId) async {
    return handleError(() async {
      await client.from('messages').delete().eq('id', messageId);
    });
  }

  /// Delete a notification
  Future<void> deleteNotification(String notificationId) async {
    return handleError(() async {
      await client.from('notifications').delete().eq('id', notificationId);
    });
  }

  /// Send a message
  Future<void> sendMessage({
    required String recipientId,
    required String subject,
    required String body,
  }) async {
    return handleError(() async {
      final currentUser = client.auth.currentUser;
      if (currentUser == null) throw Exception('User not authenticated');

      final memberResponse = await client
          .from('members')
          .select('id')
          .eq('user_id', currentUser.id)
          .single();

      final senderId = memberResponse['id'];

      await client.from('messages').insert({
        'sender_id': senderId,
        'recipient_id': recipientId,
        'subject': subject,
        'body': body,
      });
    });
  }

  /// Stream of unread counts
  Stream<int> getUnreadCountStream() {
    final currentUser = client.auth.currentUser;
    if (currentUser == null) return Stream.value(0);

    return client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', currentUser.id)
        .map((event) => event.where((e) => e['read_at'] == null).length);
  }
}
