import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_conversation.dart';
import 'package:connect_all_mobile/feature/home/domain/repository/coversatation_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetConversationsUseCase {
  final   ConversationRepository repository;
  GetConversationsUseCase(this.repository);

  Future<Either<Failure, List<EntityConversation>>> call({int page = 1}) =>
      repository.getConversations(page: page);
}