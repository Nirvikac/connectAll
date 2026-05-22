part of 'conversation_bloc.dart';

sealed class ConversationEvent extends Equatable {
  const ConversationEvent();
  @override
  List<Object?> get props => [];
}

class LoadConversations extends ConversationEvent {
  const LoadConversations();
}

class LoadMoreConversations extends ConversationEvent {
  const LoadMoreConversations();
}

class MarkConversationRead extends ConversationEvent {
  final String conversationId;
  const MarkConversationRead(this.conversationId);
  @override
  List<Object?> get props => [conversationId];
}
