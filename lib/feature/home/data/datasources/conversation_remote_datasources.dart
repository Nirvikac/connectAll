import 'package:connect_all_mobile/core/error/failure.dart';
import 'package:connect_all_mobile/core/network/api_client.dart';
import 'package:connect_all_mobile/feature/home/data/models/conversation_model.dart';
import 'package:connect_all_mobile/feature/home/data/models/message_model.dart';
import 'package:dio/dio.dart';

abstract class ConversationRemoteDatasources {
  Future<List<ConversationModel>> getConversations({int page});
  Future<List<MessageModel>> getMessages(String conversationId, {int page});
  Future<MessageModel> sendMessage(String conversationId, String content);
  Future<void> markAsRead(String conversationId);
}

class ConversationRemoteDatasourcesImpl
    implements ConversationRemoteDatasources {
  final ApiClient apiClient;
  ConversationRemoteDatasourcesImpl({required this.apiClient});

  @override
  Future<List<ConversationModel>> getConversations({int page = 1}) async {
    try {
      final res = await apiClient.dio.get(
        '/conversations',
        queryParameters: {'page': page, 'limit': 20},
      );

      final list = res.data['conversations'] as List;

      return list.map((e) => ConversationModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Failure(message: e.response?.data?['message'] ?? 'Failed');
    }
  }

  @override
  Future<List<MessageModel>> getMessages(
    String conversationId, {
    int page = 1,
  }) async {
    try {
      final res = await apiClient.dio.get(
        '/messages/$conversationId',
        queryParameters: {'page': page, 'limit': 20},
      );
      final list = res.data['messages'] as List;
      return list.map((e) => MessageModel.fromJson(e)).toList();
    } on DioException catch (e) {
      throw Failure(message: e.response?.data?['message'] ?? 'Failed');
    }
  }

  @override
  Future<MessageModel> sendMessage(
    String conversationId,
    String content,
  ) async {
    try {
      final res = await apiClient.dio.post(
        '/messages/$conversationId/reply',
        data: {'content': content},
      );
      return MessageModel.fromJson(res.data['message']);
    } on DioException catch (e) {
      throw Failure(message: e.response?.data?['message'] ?? 'Failed');
    }
  }

  @override
  Future<void> markAsRead(String conversationId) async {
    try {
      await apiClient.dio.patch('/conversations/$conversationId/read');
    } catch (_) {}
  }
}
