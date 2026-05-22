import 'package:connect_all_mobile/feature/home/domain/entity/entity_conversation.dart';
import 'package:connect_all_mobile/feature/home/presentation/widgets/avatar_widgets.dart';
import 'package:flutter/material.dart';
import 'unread_badge.dart';

class ConversationTile extends StatelessWidget {
  final EntityConversation conversation;
  final VoidCallback onTap;

  const ConversationTile({
    super.key,
    required this.conversation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: Colors.white.withOpacity(0.03),
      highlightColor: Colors.white.withOpacity(0.03),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            // Avatar with platform badge
            _AvatarWithBadge(conversation: conversation),
            const SizedBox(width: 12),

            // Name + preview
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.participant.username,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _buildPreview(),
                    style: TextStyle(
                      color: conversation.unreadCount > 0
                          ? Colors.white.withOpacity(0.65)
                          : Colors.white.withOpacity(0.35),
                      fontSize: 12,
                      fontWeight: conversation.unreadCount > 0
                          ? FontWeight.w500
                          : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Time + unread badge
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _formatTime(conversation.updatedAt),
                  style: TextStyle(
                    color: conversation.unreadCount > 0
                        ? const Color(0xFF7B7FF6)
                        : Colors.white.withOpacity(0.28),
                    fontSize: 11,
                  ),
                ),
                if (conversation.unreadCount > 0) ...[
                  const SizedBox(height: 5),
                  UnreadBadge(count: conversation.unreadCount),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _buildPreview() {
    final last = conversation.lastMessage;
    if (last == null) return 'No messages yet';
    final prefix = last.direction == 'outbound' ? 'You: ' : '';
    return '$prefix${last.content}';
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(msgDay).inDays;

    if (diff == 0) {
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    if (diff == 1) return 'Yesterday';
    if (diff < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[dt.weekday - 1];
    }
    return '${dt.day}/${dt.month}';
  }
}

class _AvatarWithBadge extends StatelessWidget {
  final EntityConversation conversation;

  const _AvatarWithBadge({required this.conversation});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AvatarWidget(
          username: conversation.participant.username,
          imageUrl: conversation.participant.profilePictureUrl,
          size: 46,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: _PlatformBadge(platform: conversation.platform),
        ),
      ],
    );
  }
}

class _PlatformBadge extends StatelessWidget {
  final String platform;

  const _PlatformBadge({required this.platform});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF0A0A0F), width: 1.5),
        gradient: platform == 'instagram'
            ? const LinearGradient(
                colors: [Color(0xFFE1306C), Color(0xFFF77737)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: platform == 'whatsapp' ? const Color(0xFF25D366) : null,
      ),
    );
  }
}