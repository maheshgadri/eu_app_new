// Video ads / message limit disabled for launch (unlimited chat):
// import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../../common/constants.dart';
import '../../repositories/chat_repository.dart';
import '../../services/api_service.dart';
import 'chat_state.dart';

/// Thrown when the user has used up their free messages.
class MessageLimitReached implements Exception {
  @override
  String toString() => 'Message limit reached';
}

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository repo;

  IO.Socket? socket;

  ChatCubit(this.repo) : super(ChatState.initial());

  // ---------------- SOCKET INITIALIZATION ----------------
  Future<void> _ensureSocket() async {
    if (socket != null) {
      if (!socket!.connected) socket!.connect();
      return;
    }

    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null || token.isEmpty) return;

    socket = IO.io(
      BASE_URL,
      IO.OptionBuilder()
          .setTransports(["websocket"])
          .enableAutoConnect()
          .enableReconnection()
          .setAuthFn((callback) {
            final current = FirebaseAuth.instance.currentUser;
            if (current == null) {
              callback({});
              return;
            }
            current.getIdToken().then(
              (t) => callback({'token': t ?? ''}),
              onError: (_) => callback({'token': ''}),
            );
          })
          .build(),
    );

    socket!.onConnect((_) {
      print("🔥 CHAT SOCKET CONNECTED");
      if (_conversationId != null) {
        socket!.emit("join_room", _conversationId.toString());
      }
    });

    socket!.onDisconnect((_) {
      print("Socket disconnected");
    });

    socket!.onConnectError((data) {
      print("❌ CHAT SOCKET CONNECT ERROR: $data");
    });

    // 🔥 LISTEN TO INCOMING MESSAGES
    socket!.on("receive_message", (data) {
      if (data is! Map) return;
      final incoming = Map<String, dynamic>.from(data);
      final incomingConvoId = incoming["conversation_id"]?.toString();
      if (_conversationId == null ||
          incomingConvoId != _conversationId.toString()) {
        return;
      }

      print("📥 Message received: $incoming");

      final updated = List<dynamic>.from(state.messages);
      final incomingId = incoming["id"];
      final alreadyExists = incomingId != null &&
          updated.any((m) => m is Map && m["id"] == incomingId);
      if (alreadyExists) return;

      updated.add(incoming);
      emit(state.copyWith(messages: updated));

      // Mark incoming messages read immediately while chat is open.
      final senderId = int.tryParse(incoming["sender_id"]?.toString() ?? "");
      if (senderId != null && senderId != _currentUserId) {
        ApiService()
            .put('/api/chat/$_conversationId/read')
            .then<void>((_) {}, onError: (_) {});
      }
    });

    socket!.connect();
  }

  int? _conversationId;
  int? _currentUserId;
  int? _receiverId;

  Future<void> loadChat(int currentUserId, int receiverId) async {
    emit(state.copyWith(loading: true, messages: const []));

    _currentUserId = currentUserId;
    _receiverId = receiverId;

    await _ensureSocket();

    // ✅ FETCH OR CREATE CHAT
    final convoData = await repo.startConversation(
      currentUserId,
      receiverId,
    );

    _conversationId = convoData["conversation_id"];

    // ✅ LOAD HISTORY
    final msgs = await repo.getMessages(_conversationId!);

    emit(state.copyWith(
      loading: false,
      conversationId: _conversationId,
      messages: msgs,
      conversationStatus: convoData["status"],
      user2Id: convoData["user2_id"],
      remaining: convoData["remaining"] ?? 5,
    ));

    // ✅ JOIN SOCKET ROOM (and onConnect above will re-join if still handshaking)
    if (socket?.connected == true) {
      socket!.emit("join_room", _conversationId.toString());
    }

    print("📌 Joined socket room: $_conversationId");
  }

  void leaveChat() {
    _conversationId = null;
  }

  void disconnectSocket() {
    _conversationId = null;
    socket?.disconnect();
    socket?.dispose();
    socket = null;
  }

  Future<void> sendMessage(int senderId, String message) async {
    if (_conversationId == null) return;

    await _ensureSocket();

    final res = await repo.sendMessage(_conversationId!, senderId, message);
    final savedMsg = res["data"] is Map
        ? Map<String, dynamic>.from(res["data"])
        : <String, dynamic>{
            "conversation_id": _conversationId,
            "sender_id": senderId,
            "message": message,
          };

    final updated = List<dynamic>.from(state.messages);
    final savedId = savedMsg["id"];
    if (savedId == null ||
        !updated.any((m) => m is Map && m["id"] == savedId)) {
      updated.add(savedMsg);
      emit(state.copyWith(messages: updated));
    }

    socket?.emit("send_message", {
      "id": savedMsg["id"],
      "conversation_id": _conversationId.toString(),
      "sender_id": senderId,
      "receiver_id": _receiverId,
      "message": message,
      "created_at": savedMsg["created_at"],
    });
    print("📤 Sent: $message");
  }
}


