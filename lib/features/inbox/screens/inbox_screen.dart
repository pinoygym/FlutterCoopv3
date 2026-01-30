import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message.dart';
import '../models/notification.dart';
import '../../../providers/data_providers.dart';
import '../widgets/message_list_item.dart';
import '../widgets/notification_list_item.dart';
import 'compose_message_screen.dart';
import 'message_detail_screen.dart';

class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key});

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Message> _messages = [];
  List<AppNotification> _notifications = [];
  bool _isLoadingMessages = true;
  bool _isLoadingNotifications = true;

  RealtimeChannel? _messageChannel;
  RealtimeChannel? _notificationChannel;
  String? _currentMemberId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _loadData();
    // _setupRealtimeSubscriptions(); // TODO: Implement in repository
    _getCurrentMemberId();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _messageChannel?.unsubscribe();
    _notificationChannel?.unsubscribe();
    super.dispose();
  }

  Future<void> _getCurrentMemberId() async {
    try {
      final repository = ref.read(memberDashboardRepositoryProvider);
      final profile = await repository.getCurrentMemberProfile();
      if (profile != null) {
        setState(() {
          _currentMemberId = profile['id'] as String;
        });
      }
    } catch (e) {
      debugPrint('Error getting member ID: $e');
    }
  }

  Future<void> _loadData() async {
    await Future.wait([_loadMessages(), _loadNotifications()]);
  }

  Future<void> _loadMessages() async {
    try {
      setState(() => _isLoadingMessages = true);
      final repository = ref.read(inboxRepositoryProvider);
      final messagesData = await repository.getMessages();

      final messages = messagesData.map((json) {
        final senderName = json['sender']?['name'] as String?;
        final recipientName = json['recipient']?['name'] as String?;

        return Message.fromJson({
          ...json,
          'sender_name': senderName,
          'recipient_name': recipientName,
        });
      }).toList();

      setState(() {
        _messages = messages;
        _isLoadingMessages = false;
      });
    } catch (e) {
      debugPrint('Error loading messages: $e');
      setState(() => _isLoadingMessages = false);
    }
  }

  Future<void> _loadNotifications() async {
    try {
      setState(() => _isLoadingNotifications = true);
      final repository = ref.read(inboxRepositoryProvider);
      final notificationsData = await repository.getNotifications();

      final notifications = notificationsData
          .map((json) => AppNotification.fromJson(json))
          .toList();

      setState(() {
        _notifications = notifications;
        _isLoadingNotifications = false;
      });
    } catch (e) {
      debugPrint('Error loading notifications: $e');
      setState(() => _isLoadingNotifications = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inbox',
                  style: GoogleFonts.inter(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Messages and Notifications',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 16),
                // Tab Bar
                TabBar(
                  controller: _tabController,
                  labelColor: const Color(0xFF10B981),
                  unselectedLabelColor: const Color(0xFF94A3B8),
                  indicatorColor: const Color(0xFF10B981),
                  labelStyle: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  unselectedLabelStyle: GoogleFonts.inter(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                  tabs: [
                    Tab(
                      text:
                          'Messages (${_messages.where((m) => m.isUnread && m.recipientId == _currentMemberId).length})',
                    ),
                    Tab(
                      text:
                          'Notifications (${_notifications.where((n) => n.isUnread).length})',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildMessagesTab(), _buildNotificationsTab()],
            ),
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ComposeMessageScreen(),
                  ),
                );
                if (result == true) {
                  _loadMessages();
                }
              },
              backgroundColor: const Color(0xFF10B981),
              icon: const Icon(Icons.edit, color: Colors.white),
              label: Text(
                'New Message',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildMessagesTab() {
    if (_isLoadingMessages) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_messages.isEmpty) {
      return _buildEmptyState(
        icon: Icons.inbox_rounded,
        title: 'No messages yet',
        subtitle: 'Your messages will appear here',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMessages,
      child: ListView.builder(
        itemCount: _messages.length,
        itemBuilder: (context, index) {
          final message = _messages[index];
          final isCurrentUserSender = message.senderId == _currentMemberId;

          return MessageListItem(
            message: message,
            isCurrentUserSender: isCurrentUserSender,
            onTap: () async {
              // Mark as read if current user is recipient and message is unread
              if (!isCurrentUserSender && message.isUnread) {
                await ref
                    .read(inboxRepositoryProvider)
                    .markMessageAsRead(message.id);
              }

              if (context.mounted) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MessageDetailScreen(
                      message: message,
                      isCurrentUserSender: isCurrentUserSender,
                    ),
                  ),
                );
                // Reload messages after returning
                _loadMessages();
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationsTab() {
    if (_isLoadingNotifications) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_notifications.isEmpty) {
      return _buildEmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'No notifications yet',
        subtitle: 'Your notifications will appear here',
      );
    }

    return RefreshIndicator(
      onRefresh: _loadNotifications,
      child: ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification = _notifications[index];

          return NotificationListItem(
            notification: notification,
            onTap: () async {
              // Mark as read
              if (notification.isUnread) {
                await ref
                    .read(inboxRepositoryProvider)
                    .markNotificationAsRead(notification.id);
                setState(() {
                  _notifications[index] = notification.copyWith(
                    readAt: DateTime.now(),
                  );
                });
              }

              // Navigate to action URL if present
              if (notification.actionUrl != null) {
                // TODO: Implement navigation based on action URL
                debugPrint('Navigate to: ${notification.actionUrl}');
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: const Color(0xFF10B981).withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF94A3B8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
