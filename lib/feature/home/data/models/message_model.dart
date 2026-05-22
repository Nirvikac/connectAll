import 'package:connect_all_mobile/feature/home/domain/entity/entity_message.dart';

class MessageModel extends EntityMessage {
  const MessageModel({
    required super.id,
    required super.conversationId,
    required super.direction,
    required super.content,
    required super.messageType,
    super.mediaUrl,
    required super.isRead,
    required super.sentAt,
  });
  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: json['_id'] ?? '',
    conversationId: json['conversationId'] ?? '',
    direction: json['direction'] ?? 'inbound',
    content: json['content'] ?? '',
    messageType: json['messageType'] ?? 'text',
    mediaUrl: json['mediaUrl'],
    isRead: json['isRead'] ?? false,
    sentAt: DateTime.tryParse(json['sentAt'] ?? '') ?? DateTime.now(),
  );
}
