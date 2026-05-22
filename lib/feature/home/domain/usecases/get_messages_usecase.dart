import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_message.dart';
import 'package:connect_all_mobile/feature/home/domain/repository/coversatation_repository.dart';
import 'package:fpdart/fpdart.dart';

class GetMessagesUseCase {
  final ConversationRepository repository;
  GetMessagesUseCase(this.repository);

  Future<Either<Failure, List<EntityMessage>>> call(String id, {int page = 1}) =>
      repository.getMessages(id, page: page);
}