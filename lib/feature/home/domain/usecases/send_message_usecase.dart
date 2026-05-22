import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_message.dart';
import 'package:connect_all_mobile/feature/home/domain/repository/coversatation_repository.dart';
import 'package:fpdart/fpdart.dart';

class SendMessageUseCase {
  final ConversationRepository repository;
  SendMessageUseCase(this.repository);

  Future<Either<Failure, EntityMessage>> call(String id, String content) =>
      repository.sendMessage(id, content);
}