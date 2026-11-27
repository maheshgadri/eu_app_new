import 'package:dio/dio.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../repositories/chat_repository.dart';
import 'chat_state.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'chat_state.dart';


import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../../repositories/chat_repository.dart';
import 'chat_state.dart';

/// Thrown when the user has used up their free messages.
class MessageLimitReached implements Exception {
  @override
  String toString() => 'Message limit reached';
}

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository repo;

  IO.Socket? socket;

  ChatCubit(this.repo) : super(ChatState.initial()) {
    _initSocket();
  }

  // ---------------- SOCKET INITIALIZATION ----------------
  void _initSocket() {
    socket = IO.io(
      "https://4097-114-143-109-126.ngrok-free.app",   // your NGROK URL
      IO.OptionBuilder()
          .setTransports(["websocket"])
          .enableAutoConnect()
          .build(),
    );

    socket!.onConnect((_) {
      print("🔥 SOCKET CONNECTED");
    });

    socket!.onDisconnect((_) {
      print("Socket disconnected");
    });

    // 🔥 LISTEN TO INCOMING MESSAGES
    socket!.on("receive_message", (data) {
      print("📥 Message received: $data");

      final updated = List<Map<String, dynamic>>.from(state.messages);
      updated.add(data);

      emit(state.copyWith(messages: updated));
    });
  }

  int? _conversationId;
  int? _currentUserId;
  int? _receiverId;

  Future<void> loadChat(int currentUserId, int receiverId) async {
    emit(state.copyWith(loading: true));

    _currentUserId = currentUserId;
    _receiverId = receiverId;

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

    // ✅ JOIN SOCKET ROOM
    socket!.emit("join_room", _conversationId.toString());

    print("📌 Joined socket room: $_conversationId");
  }
  // ---------------- LOAD CHAT ----------------
  // Future<void> loadChat(int currentUserId, int receiverId) async {
  //   emit(state.copyWith(loading: true));
  //
  //   _currentUserId = currentUserId;
  //   _receiverId = receiverId;
  //
  //   // FETCH OR CREATE CHAT
  //   // _conversationId = await repo.startConversation(currentUserId, receiverId);
  //   final convoData = await repo.startConversation(
  //     currentUserId,
  //     receiverId,
  //   );
  //
  //   _conversationId = convoData["conversation_id"];
  //
  //   final status = convoData["status"];
  //   // LOAD HISTORY
  //   final msgs = await repo.getMessages(_conversationId!);
  //
  //   emit(state.copyWith(
  //     loading: false,
  //     conversationId: _conversationId,
  //     messages: msgs,
  //     conversationStatus: status,
  //   ));
  //
  //   // 🔥 JOIN SOCKET ROOM
  //   socket!.emit("join_room", _conversationId.toString());
  //   print("📌 Joined socket room: $_conversationId");
  // }

  // ---------------- SEND MESSAGE ----------------
  // Future<void> sendMessage(int senderId, String message) async {
  //   if (_conversationId == null) return;
  //
  //   // 1️⃣ SAVE TO DATABASE (API)
  //   await repo.sendMessage(_conversationId!, senderId, message);
  //
  //   // // 2️⃣ SEND REAL-TIME TO SOCKET
  //   // socket!.emit("send_message", {
  //   //   "room": _conversationId.toString(),
  //   //   "sender_id": senderId,
  //   //   "receiver_id": _receiverId,
  //   //   "message": message,
  //   // });
  //   socket!.emit("send_message", {
  //     "conversation_id": _conversationId.toString(),
  //     "sender_id": senderId,
  //     "receiver_id": _receiverId,
  //     "message": message,
  //   });
  //
  //
  //   print("📤 Sent: $message");
  // }

  Future<void> sendMessage(int senderId, String message) async {
    if (_conversationId == null) return;

    if (state.remaining <= 0) throw MessageLimitReached();

    try {
      final res = await repo.sendMessage(_conversationId!, senderId, message);

      socket!.emit("send_message", {
        "conversation_id": _conversationId.toString(),
        "sender_id": senderId,
        "receiver_id": _receiverId,
        "message": message,
      });

      emit(state.copyWith(remaining: res["remaining"] ?? state.remaining - 1));
    } on DioException catch (e) {
      if (e.response?.statusCode == 403 &&
          e.response?.data is Map &&
          e.response?.data["code"] == "LIMIT_REACHED") {
        emit(state.copyWith(remaining: 0));
        throw MessageLimitReached();
      }
      rethrow;
    }
    print("📤 Sent: $message");
  }

  /// Call after the user finished watching a rewarded ad.
  Future<void> unlockMore(int userId) async {
    if (_conversationId == null) return;
    final remaining = await repo.unlockMessages(_conversationId!, userId);
    emit(state.copyWith(remaining: remaining));
  }
}


