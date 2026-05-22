import 'package:connect_all_mobile/feature/home/domain/entity/entity_conversation.dart';

class ConversationModel extends EntityConversation {
  const ConversationModel({
    required super.id,
    required super.platform,
    required super.participant,
    super.lastMessage,
    required super.unreadCount,
    required super.updatedAt,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['_id'] ?? " ",
      platform: json['platform'] ?? " ",
      participant: ParticipantModel.fromJson(json['participant'] ?? {}),
      lastMessage: LastMessageModel.fromJson(json['lastMessage'] ?? {}),
      unreadCount: json['unreadCount'] ?? 0,
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toString()),
    );
  }
}

class ParticipantModel extends Participant {
  const ParticipantModel({
    required super.externalUserId,
    required super.username,
    super.profilePictureUrl,
  });

  factory ParticipantModel.fromJson(Map<String, dynamic> json) =>
      ParticipantModel(
        externalUserId: json['externalUserId'] ?? '',
        username: json['username'] ?? '',
        profilePictureUrl: json['profilePictureUrl'],
      );
}

class LastMessageModel extends LastMessage {
  const LastMessageModel({
    required super.content,
    required super.timestamp,
    required super.direction,
  });

  factory LastMessageModel.fromJson(Map<String, dynamic> json) =>
      LastMessageModel(
        content: json['content'] ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
        direction: json['direction'] ?? 'inbound',
      );
}
