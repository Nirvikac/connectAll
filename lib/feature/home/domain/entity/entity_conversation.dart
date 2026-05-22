import 'package:equatable/equatable.dart';

class EntityConversation extends Equatable {
  final String id;
  final String platform;
  final Participant participant;
  final LastMessage? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;

  const EntityConversation({
    required this.id,
    required this.platform,
    required this.participant,
    this.lastMessage,
    required this.unreadCount,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, platform, participant, lastMessage, unreadCount, updatedAt];
}

class Participant extends Equatable {
  final String externalUserId;
  final String username;
  final String? profilePictureUrl;

  const Participant({
    required this.externalUserId,
    required this.username,
    this.profilePictureUrl,
  });
  @override
  List<Object?> get props => [externalUserId, username, profilePictureUrl];
}

class LastMessage extends Equatable {
  final String content;
  final DateTime timestamp;
  final String direction;

  const LastMessage({
    required this.content,
    required this.timestamp,
    required this.direction,
  });
  @override
  List<Object?> get props => [content, timestamp, direction];
}
