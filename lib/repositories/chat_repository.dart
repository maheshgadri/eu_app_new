import 'dart:convert';
import 'package:http/http.dart' as http;

import 'dart:convert';
import '../services/api_service.dart';

import '../services/api_service.dart';

class ChatRepository {
  final ApiService api = ApiService();

  /// Start a conversation
  ///

  // Future<int> startConversation(int user1, int user2) async {
  Future<Map<String, dynamic>> startConversation(
      int user1,
      int user2,
      ) async{
    final res = await api.post(
      '/api/chat/start',
      data: {
        "user1_id": user1,
        "user2_id": user2,
      },
    );
    return res.data;
    // return res.data["conversation_id"];
  }

  /// Get messages
  Future<List<dynamic>> getMessages(int conversationId) async {
    // final res = await api.get('/api/chat/$conversationId');
    final res = await api.get('/api/chat/$conversationId/messages');
    return res.data;
  }

  /// Send a message
  Future<Map<String, dynamic>> sendMessage(
      int conversationId, int senderId, String message) async {

    final res = await api.post(
      '/api/chat/send',
      data: {
        "conversation_id": conversationId,
        "sender_id": senderId,
        "message": message,
      },
    );

    return res.data;
  }

  /// Grants more messages after a rewarded ad was watched.
  Future<int> unlockMessages(int conversationId, int userId) async {
    final res = await api.post(
      '/api/chat/unlock',
      data: {"conversation_id": conversationId, "user_id": userId},
    );
    return res.data["remaining"] as int;
  }
}


