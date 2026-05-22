import 'package:connect_all_mobile/core/injection/di.dart';
import 'package:connect_all_mobile/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:connect_all_mobile/feature/home/presentation/bloc/conversation_bloc.dart';
import 'package:connect_all_mobile/feature/home/presentation/widgets/conversation_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'chat_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          sl<ConversationBloc>()..add(const LoadConversations()),
      child: Scaffold(
        backgroundColor: const Color(0xFF0A0A0F),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ElevatedButton(
                onPressed: () {
                  context.read<AuthBloc>().add(
                    const LogoutRequested(),
                  ); // ← trigger logout event on AuthBloc
                },
                child: const Text('Logout'),
              ),
              _InboxHeader(),
              _FilterChips(),
              const Expanded(child: _ConversationList()),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Header ────────────────────────────────────────────────────────────────────

class _InboxHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Inbox',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  color: Colors.white.withOpacity(0.3),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(
                  'Search conversations...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.25),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Filter chips ──────────────────────────────────────────────────────────────

class _FilterChips extends StatefulWidget {
  @override
  State<_FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends State<_FilterChips> {
  int _selected = 0;
  final _filters = ['All', 'Instagram', 'Unread'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final isActive = i == _selected;
          return GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF7B7FF6)
                    : Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _filters[i],
                style: TextStyle(
                  color: isActive
                      ? Colors.white
                      : Colors.white.withOpacity(0.45),
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Conversation list ─────────────────────────────────────────────────────────

class _ConversationList extends StatelessWidget {
  const _ConversationList();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ConversationBloc, ConversationState>(
      listener: (context, state) {},
      builder: (context, state) {
        if (state is ConversationLoading) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF7B7FF6)),
          );
        }

        if (state is ConversationError) {
          return _ErrorView(
            message: state.message,
            onRetry: () =>
                context.read<ConversationBloc>().add(const LoadConversations()),
          );
        }

        if (state is ConversationLoaded) {
          if (state.conversations.isEmpty) {
            return const _EmptyView();
          }

          return RefreshIndicator(
            color: const Color(0xFF7B7FF6),
            backgroundColor: const Color(0xFF1A1A2E),
            onRefresh: () async {
              context.read<ConversationBloc>().add(const LoadConversations());
            },
            child: ListView.separated(
              padding: const EdgeInsets.only(top: 14, bottom: 20),
              itemCount: state.conversations.length,
              separatorBuilder: (_, __) => Divider(
                color: Colors.white.withOpacity(0.06),
                height: 0.5,
                indent: 20,
              ),
              itemBuilder: (context, index) {
                final conv = state.conversations[index];
                return ConversationTile(
                  conversation: conv,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatPage(conversation: conv),
                    ),
                  ),
                );
              },
            ),
          );
        }

        return const SizedBox();
      },
    );
  }
}

// ── Error view ────────────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.wifi_off_rounded,
            color: Colors.white.withOpacity(0.2),
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(
              color: Colors.white.withOpacity(0.4),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF7B7FF6).withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF7B7FF6).withOpacity(0.3),
                ),
              ),
              child: const Text(
                'Try again',
                style: TextStyle(
                  color: Color(0xFF7B7FF6),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Empty view ────────────────────────────────────────────────────────────────

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.all_inbox_rounded,
            color: Colors.white.withOpacity(0.1),
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            'No conversations yet',
            style: TextStyle(
              color: Colors.white.withOpacity(0.35),
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Connect Instagram to see your DMs here',
            style: TextStyle(
              color: Colors.white.withOpacity(0.2),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
