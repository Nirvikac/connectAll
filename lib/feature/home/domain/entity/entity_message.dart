import 'package:equatable/equatable.dart';

class EntityMessage extends Equatable {
  final String id;
  final String conversationId;
  final String direction;
  final String content;
  final String messageType;
  final String? mediaUrl;
  final bool isRead;
  final DateTime sentAt;

  const EntityMessage({
    required this.id,
    required this.conversationId,
    required this.direction,
    required this.content,
    required this.messageType,
    this.mediaUrl,
    required this.isRead,
    required this.sentAt,
  });

  bool get isOutbound => direction == 'outbound';

  // 🆕 add this
  factory EntityMessage.fromJson(Map<String, dynamic> json) {
    return EntityMessage(
      id: json['_id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      direction: json['direction']?.toString() ?? 'outbound',
      content: json['content']?.toString() ?? '',
      messageType: json['messageType']?.toString() ?? 'text',
      mediaUrl: json['mediaUrl']?.toString(),
      isRead: json['isRead'] as bool? ?? false,
      sentAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    conversationId,
    direction,
    content,
    messageType,
    mediaUrl,
    isRead,
    sentAt,
  ];
}
