import 'package:connect_all_mobile/core/injection/di.dart';
import 'package:connect_all_mobile/feature/home/domain/entity/entity_conversation.dart';
import 'package:connect_all_mobile/feature/home/presentation/bloc/message_bloc.dart';
import 'package:connect_all_mobile/feature/home/presentation/widgets/avatar_widgets.dart';
import 'package:connect_all_mobile/feature/home/presentation/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatPage extends StatefulWidget {
  final EntityConversation conversation;

  const ChatPage({super.key, required this.conversation});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _showSend = false;
  late MessageBloc _messageBloc; // 🆕

  @override
  void initState() {
    super.initState();

    // 🆕 create bloc and load once here
    _messageBloc = sl<MessageBloc>()..add(LoadMessages(widget.conversation.id));

    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _showSend) {
        setState(() => _showSend = hasText);
      }
    });
  }

  @override
  void dispose() {
    _messageBloc.close(); // 🆕 close the bloc when leaving
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage(BuildContext context) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<MessageBloc>().add(
      SendMessage(conversationId: widget.conversation.id, content: text),
    );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _messageBloc,
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0F),
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            Expanded(child: _buildMessageList()),
            _buildInputBar(context),
          ],
        ),
      ),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF0A0A0F),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          color: Colors.white54,
          size: 18,
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Row(
        children: [
          AvatarWidget(
            username: widget.conversation.participant.username,
            imageUrl: widget.conversation.participant.profilePictureUrl,
            size: 34,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.conversation.participant.username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Instagram',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.35),
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(0.5),
        child: Divider(color: Colors.white.withOpacity(0.07), height: 0.5),
      ),
    );
  }

  // ── Message list ───────────────────────────────────────────────────────────

  Widget _buildMessageList() {
    return BlocConsumer<MessageBloc, MessageState>(
      listener: (context, state) {
        if (state is MessageLoaded) _scrollToBottom();
      },
      builder: (context, state) {
        if (state is MessageLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF7B7FF6)),
          );
        }

        if (state is MessageError) {
          return Center(
            child: Text(
              state.message,
              style: TextStyle(color: Colors.white.withOpacity(0.4)),
            ),
          );
        }

        if (state is MessageLoaded) {
          if (state.messages.isEmpty) {
            return Center(
              child: Text(
                'No messages yet\nSay hello! 👋',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.25),
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
            );
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: state.messages.length,
            itemBuilder: (context, index) {
              final message = state.messages[index];

              // Show date divider when day changes
              final showDate =
                  index == 0 ||
                  !_isSameDay(state.messages[index - 1].sentAt, message.sentAt);

              return Column(
                children: [
                  if (showDate) _DateDivider(date: message.sentAt),
                  MessageBubble(message: message),
                ],
              );
            },
          );
        }

        return const SizedBox();
      },
    );
  }

  // ── Input bar ──────────────────────────────────────────────────────────────

  Widget _buildInputBar(BuildContext context) {
    return BlocBuilder<MessageBloc, MessageState>(
      builder: (context, state) {
        final isSending = state is MessageSending;

        return Container(
          padding: EdgeInsets.fromLTRB(
            14,
            10,
            14,
            MediaQuery.of(context).viewInsets.bottom > 0 ? 10 : 24,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A0F),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.07)),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 120),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: TextField(
                    controller: _controller,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Message...',
                      hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.22),
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _showSend
                      ? const Color(0xFF7B7FF6)
                      : Colors.white.withOpacity(0.07),
                  shape: BoxShape.circle,
                ),
                child: GestureDetector(
                  onTap: isSending ? null : () => _sendMessage(context),
                  child: isSending
                      ? const Padding(
                          padding: EdgeInsets.all(11),
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Icon(
                          Icons.send_rounded,
                          color: _showSend
                              ? Colors.white
                              : Colors.white.withOpacity(0.3),
                          size: 17,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

// ── Date divider ──────────────────────────────────────────────────────────────

class _DateDivider extends StatelessWidget {
  final DateTime date;

  const _DateDivider({required this.date});

  String _formatDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final msgDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(msgDay).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: Colors.white.withOpacity(0.07),
              thickness: 0.5,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              _formatDate(),
              style: TextStyle(
                color: Colors.white.withOpacity(0.25),
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: Divider(
              color: Colors.white.withOpacity(0.07),
              thickness: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
