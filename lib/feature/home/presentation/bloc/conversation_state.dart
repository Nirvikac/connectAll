part of 'conversation_bloc.dart';

sealed class ConversationState extends Equatable {
  const ConversationState();
  @override List<Object?> get props => [];
}

class ConversationInitial extends ConversationState {}
class ConversationLoading extends ConversationState {}

class ConversationLoaded extends ConversationState {
  final List<EntityConversation> conversations;
  final bool hasMore;
  const ConversationLoaded({required this.conversations, this.hasMore = true});
  @override List<Object?> get props => [conversations, hasMore];
}

class ConversationError extends ConversationState {
  final String message;
  const ConversationError(this.message);
  @override List<Object?> get props => [message];
}