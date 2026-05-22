import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_conversation.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_message.dart';
import 'package:fpdart/fpdart.dart';

abstract class ConversationRepository {
  Future<Either<Failure, List<EntityConversation>>> getConversations({
    int page,
  });
  Future<Either<Failure, List<EntityMessage>>> getMessages(
    String conversationId, {
    int page,
  });
  Future<Either<Failure, EntityMessage>> sendMessage(
    String conversationId,
    String content,
  );
  Future<void> markAsRead(String conversationId);
}
