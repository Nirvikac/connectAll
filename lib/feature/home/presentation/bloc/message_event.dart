part of 'message_bloc.dart';

abstract class MessageEvent extends Equatable {
  const MessageEvent();
  @override List<Object?> get props => [];
}

class LoadMessages extends MessageEvent {
  final String conversationId;
  const LoadMessages(this.conversationId);
  @override List<Object?> get props => [conversationId];
}

class SendMessage extends MessageEvent {
  final String conversationId;
  final String content;
  const SendMessage({required this.conversationId, required this.content});
  @override List<Object?> get props => [conversationId, content];
}

class NewMessageReceived extends MessageEvent {
  final EntityMessage message;
  const NewMessageReceived(this.message);
  @override List<Object?> get props => [message];
}