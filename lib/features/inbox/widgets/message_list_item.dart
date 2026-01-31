import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/message.dart';

/// Reusable widget for displaying a message in a list
class MessageListItem extends StatelessWidget {
  final Message message;
  final bool isCurrentUserSender;
  final VoidCallback onTap;

  const MessageListItem({
    super.key,
    required this.message,
    required this.isCurrentUserSender,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final otherPersonName = isCurrentUserSender
        ? message.recipientName ?? 'Unknown'
        : message.senderName ?? 'Unknown';

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: message.isUnread && !isCurrentUserSender
              ? const Color(0xFFF0FDF4) // Green 50
              : Colors.white,
          border: const Border(
            bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            CircleAvatar(
              radius: 24,
              backgroundColor: const Color(0xFF10B981).withValues(alpha: 0.1),
              child: Text(
                otherPersonName[0].toUpperCase(),
                style: GoogleFonts.inter(
                  color: const Color(0xFF10B981),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Message content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Name
                      Expanded(
                        child: Text(
                          otherPersonName,
                          style: GoogleFonts.inter(
                            fontWeight: message.isUnread && !isCurrentUserSender
                                ? FontWeight.bold
                                : FontWeight.w600,
                            fontSize: 15,
                            color: const Color(0xFF0F172A),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Timestamp
                      Text(
                        _formatTimestamp(message.createdAt),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Subject
                  Text(
                    message.subject,
                    style: GoogleFonts.inter(
                      fontWeight: message.isUnread && !isCurrentUserSender
                          ? FontWeight.w600
                          : FontWeight.normal,
                      fontSize: 14,
                      color: const Color(0xFF334155),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),

                  // Preview
                  Text(
                    message.preview,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF64748B),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Unread indicator
            if (message.isUnread && !isCurrentUserSender) ...[
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      return DateFormat('h:mm a').format(timestamp);
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return DateFormat('EEE').format(timestamp);
    } else {
      return DateFormat('MMM d').format(timestamp);
    }
  }
}
