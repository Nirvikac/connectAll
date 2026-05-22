import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/feature/home/data/datasources/conversation_remote_datasources.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_conversation.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_message.dart';
import 'package:connect_all_mobile/feature/home/domain/repository/coversatation_repository.dart';
import 'package:fpdart/fpdart.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  final ConversationRemoteDatasources remoteDataSource;
  ConversationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<EntityConversation>>> getConversations({
    int page = 1,
  }) async {
    try {
      return Right(await remoteDataSource.getConversations(page: page));
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, List<EntityMessage>>> getMessages(
    String id, {
    int page = 1,
  }) async {
    try {
      return Right(await remoteDataSource.getMessages(id, page: page));
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<Either<Failure, EntityMessage>> sendMessage(
    String id,
    String content,
  ) async {
    try {
      return Right(await remoteDataSource.sendMessage(id, content));
    } on Failure catch (e) {
      return Left(e);
    }
  }

  @override
  Future<void> markAsRead(String id) => remoteDataSource.markAsRead(id);
}
