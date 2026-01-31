import 'base_repository.dart';
import '../../logic/cache_service.dart';

class InboxRepository extends BaseRepository {
  final _cache = CacheService();
  InboxRepository({super.client});

  static const String _messagesCacheKey = 'inbox_messages_';
  static const String _notificationsCacheKey = 'inbox_notifications';
  static const String _unreadMsgCountKey = 'unread_msg_count';
  static const String _unreadNotifCountKey = 'unread_notif_count';

  /// Get messages for current user
  Future<List<Map<String, dynamic>>> getMessages({
    int page = 0,
    int limit = 20,
  }) async {
    final cacheKey = '${_messagesCacheKey}page_${page}_limit_$limit';
    try {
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
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);
      await _cache.save(cacheKey, data);
      return data;
    } catch (e) {
      final cached = await _cache.get(cacheKey);
      if (cached != null) return List<Map<String, dynamic>>.from(cached);
      // Propagate error only if no cache to fallback on (or empty cache if that's preferred, but let's rethrow for now to show error states if completely offline with no data)
      // Actually for "offline" support, if we have no cache, we probably want to return default or rethrow.
      // Re-throwing allows the UI to handle the error state.
      rethrow;
    }
  }

  /// Get unread message count
  Future<int> getUnreadMessageCount() async {
    try {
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

      final count = (response as List).length;
      await _cache.save(_unreadMsgCountKey, count);
      return count;
    } catch (e) {
      final cached = await _cache.get(_unreadMsgCountKey);
      if (cached != null) return cached as int;
      return 0;
    }
  }

  /// Get unread notifications
  Future<List<Map<String, dynamic>>> getNotifications({
    int page = 0,
    int limit = 20,
  }) async {
    final cacheKey = '${_notificationsCacheKey}_page_${page}_limit_$limit';
    try {
      final currentUser = client.auth.currentUser;
      if (currentUser == null) return [];

      final response = await client
          .from('notifications')
          .select()
          .eq('user_id', currentUser.id)
          .order('created_at', ascending: false)
          .range(page * limit, (page + 1) * limit - 1);

      final data = List<Map<String, dynamic>>.from(response);
      await _cache.save(cacheKey, data);
      return data;
    } catch (e) {
      final cached = await _cache.get(cacheKey);
      if (cached != null) return List<Map<String, dynamic>>.from(cached);
      return [];
    }
  }

  /// Get unread notification count
  Future<int> getUnreadNotificationCount() async {
    try {
      final currentUser = client.auth.currentUser;
      if (currentUser == null) return 0;

      final response = await client
          .from('notifications')
          .select('id')
          .eq('user_id', currentUser.id)
          .isFilter('read_at', null);

      final count = (response as List).length;
      await _cache.save(_unreadNotifCountKey, count);
      return count;
    } catch (e) {
      final cached = await _cache.get(_unreadNotifCountKey);
      if (cached != null) return cached as int;
      return 0;
    }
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
