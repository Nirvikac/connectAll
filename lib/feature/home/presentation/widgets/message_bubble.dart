import 'package:connect_all_mobile/feature/home/domain/entity/entity_message.dart';
import 'package:flutter/material.dart';
 
class MessageBubble extends StatelessWidget {
  final EntityMessage message;

  const MessageBubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final isOut = message.isOutbound;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment:
            isOut ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Align(
            alignment: isOut ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: isOut
                    ? const Color(0xFF7B7FF6)
                    : Colors.white.withOpacity(0.09),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isOut ? 18 : 4),
                  bottomRight: Radius.circular(isOut ? 4 : 18),
                ),
              ),
              child: _buildContent(),
            ),
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              _formatTime(message.sentAt),
              style: TextStyle(
                color: Colors.white.withOpacity(0.22),
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (message.messageType) {
      case 'image':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                message.mediaUrl ?? '',
                width: 200,
                height: 150,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 200,
                  height: 150,
                  color: Colors.white.withOpacity(0.05),
                  child: const Icon(Icons.image_rounded, color: Colors.white30),
                ),
              ),
            ),
            if (message.content.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                message.content,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
            ],
          ],
        );

      default:
        return Text(
          message.content,
          style: TextStyle(
            color: message.isOutbound
                ? Colors.white
                : Colors.white.withOpacity(0.9),
            fontSize: 13,
            height: 1.5,
          ),
        );
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}