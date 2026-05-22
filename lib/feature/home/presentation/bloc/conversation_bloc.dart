import 'package:bloc/bloc.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_conversation.dart';
import 'package:connect_all_mobile/feature/home/domain/repository/coversatation_repository.dart';
import 'package:connect_all_mobile/feature/home/domain/usecases/get_conversation_usecase.dart';
import 'package:equatable/equatable.dart';

part 'conversation_event.dart';
part 'conversation_state.dart';

class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  final GetConversationsUseCase getConversationsUseCase;
  final ConversationRepository conversationRepository;

  int _page = 1;

  ConversationBloc({
    required this.getConversationsUseCase,
    required this.conversationRepository,
  }) : super(ConversationInitial()) {
    on<LoadConversations>(_onLoad);
    on<LoadMoreConversations>(_onLoadMore);
    on<MarkConversationRead>(_onMarkRead);
  }

  Future<void> _onLoad(
    LoadConversations e,
    Emitter<ConversationState> emit,
  ) async {
    _page = 1;
    print('BLOC: LoadConversations fired'); // ← add this

    emit(ConversationLoading());
    final result = await getConversationsUseCase(page: _page);
    result.fold(
      (f) {
        print('BLOC: Error occurred: ${f.message}'); // ← add this
        emit(ConversationError(f.message));
      },
      (list) => emit(
        ConversationLoaded(conversations: list, hasMore: list.length == 20),
      ),
    );
  }

  Future<void> _onLoadMore(
    LoadMoreConversations e,
    Emitter<ConversationState> emit,
  ) async {
    if (state is! ConversationLoaded) return;
    final current = (state as ConversationLoaded).conversations;
    _page++;
    final result = await getConversationsUseCase(page: _page);
    result.fold(
      (f) => emit(ConversationError(f.message)),
      (list) => emit(
        ConversationLoaded(
          conversations: [...current, ...list],
          hasMore: list.length == 20,
        ),
      ),
    );
  }

  Future<void> _onMarkRead(
    MarkConversationRead e,
    Emitter<ConversationState> emit,
  ) async {
    await conversationRepository.markAsRead(e.conversationId);
  }
}
