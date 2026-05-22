import 'package:bloc/bloc.dart';
import 'package:connect_all_mobile/core/socket/socket_service.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_message.dart';
import 'package:connect_all_mobile/feature/home/domain/usecases/get_messages_usecase.dart';
import 'package:connect_all_mobile/feature/home/domain/usecases/send_message_usecase.dart';
import 'package:equatable/equatable.dart';

part 'message_event.dart';
part 'message_state.dart';

class MessageBloc extends Bloc<MessageEvent, MessageState> {
  final GetMessagesUseCase getMessagesUseCase;
  final SendMessageUseCase sendMessageUseCase;
  final SocketService socketService;

  MessageBloc({
    required this.getMessagesUseCase,
    required this.sendMessageUseCase,
    required this.socketService,
  }) : super(MessageInitial()) {
    on<LoadMessages>(_onLoad);
    on<SendMessage>(_onSend);
    on<NewMessageReceived>(_onNewMessage);
  }

  Future<void> _onLoad(LoadMessages e, Emitter<MessageState> emit) async {
    emit(MessageLoading());

    socketService.joinConversation(e.conversationId);
    socketService.onNewMessage((msg) {
      print('📨 New message received: $msg'); // do you see this?

      final message = EntityMessage.fromJson(msg['message']);
      add(NewMessageReceived(message));
    });

    final result = await getMessagesUseCase(e.conversationId);
    result.fold(
      (f) => emit(MessageError(f.message)),
      (list) => emit(MessageLoaded(list.reversed.toList())),
    );
  }

  Future<void> _onSend(SendMessage e, Emitter<MessageState> emit) async {
    if (state is! MessageLoaded) return;
    final current = (state as MessageLoaded).messages;
    emit(MessageSending(current));
    final result = await sendMessageUseCase(e.conversationId, e.content);
    result.fold(
      (f) => emit(MessageError(f.message)),
      (msg) => emit(MessageLoaded([...current, msg])),
    );
  }

  void _onNewMessage(NewMessageReceived e, Emitter<MessageState> emit) {
    if (state is! MessageLoaded) return;
    final current = (state as MessageLoaded).messages;
    emit(MessageLoaded([...current, e.message]));
  }

  // 🆕 Clean up when bloc closes
  @override
  Future<void> close() {
    socketService.offNewMessage();
    return super.close();
  }
}
