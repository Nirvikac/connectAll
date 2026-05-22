import 'package:connect_all_mobile/core/network/network_constants.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../storage/storage_service.dart';

class SocketService {
  final StorageService storageService;

  io.Socket? _socket;
  SocketService({required this.storageService});

  // --connect to socket server
  Future<void> connect() async {
    print('🔄 connect() called'); // 🆕
    final token = await storageService.read('jwt');
    print('🔑 Token: $token'); // 🆕
    if (token == null) {
      print('❌ No token found'); // 🆕

      return;
    }

    _socket = io.io(
      NetworkConstants.socketUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableAutoConnect()
          .setAuth({'token': token})
          .build(),
    );

    _socket!.onConnect((_) {
      print('🟢 Socket connected');
    });
    _socket!.onDisconnect((_) {
      print('🔴 Socket disconnected');
    });
    _socket!.onConnectError((data) {
      print('🔴 Socket connection error: $data');
    });
  }

  // --disconnect from socket server
  void disconnect() {
    _socket?.disconnect();
    _socket = null;
  }

  // ── Rooms ────────────────────────────────────────────
  void joinConversation(String conversationId) {
    print('📤 Joining room: conversation:$conversationId'); // 🆕

    _socket?.emit('conversation:join', {'conversationId': conversationId});
  }

  void leaveConversation(String conversationId) {
    print('📤 Leaving room: conversation:$conversationId'); // 🆕
    _socket?.emit('conversation:leave', {'conversationId': conversationId});
  }

  // ── Typing ───────────────────────────────────────────
  void sendTypingStart(String conversationId) {
    print('📤 Sending typing start: conversation:$conversationId'); // 🆕
    _socket?.emit('typing:start', {'conversationId': conversationId});
  }

  void sendTypingStop(String conversationId) {
    print('📤 Sending typing stop: conversation:$conversationId'); // 🆕
    _socket?.emit('typing:stop', {'conversationId': conversationId});
  }

  // ── Listen for new messages ──────────────────────────
  void onNewMessage(Function(Map<String, dynamic>) callback) {
    _socket?.on('message:new', (data) {
      callback(data as Map<String, dynamic>);
    });
  }

  // ── Remove listener ──────────────────────────────────
  void offNewMessage() {
    _socket?.off('message:new');
  }
}
