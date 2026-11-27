import 'package:equatable/equatable.dart';

class ChatState extends Equatable {
  final bool loading;
  final int? conversationId;
  final List<dynamic> messages;
  final String? conversationStatus;

  final int? user2Id;
  final int remaining; // free/unlocked messages the current user can still send

  const ChatState({
    this.loading = false,
    this.conversationId,
    this.messages = const [],
    this.conversationStatus,
    this.user2Id,
    this.remaining = 5,
  });

  const ChatState.initial()
      : loading = false,
        conversationId = null,
        messages = const [],
        conversationStatus= null,
        user2Id = null,
        remaining = 5;



  ChatState copyWith({
    bool? loading,
    int? conversationId,
    List<dynamic>? messages,
    String? conversationStatus,
    int? user2Id,
    int? remaining,
  }) {
    return ChatState(
      loading: loading ?? this.loading,
      conversationId: conversationId ?? this.conversationId,
      messages: messages ?? this.messages,
      conversationStatus:
      conversationStatus ?? this.conversationStatus,
      user2Id: user2Id ?? this.user2Id,
      remaining: remaining ?? this.remaining,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    conversationId,
    messages,
    conversationStatus,
    user2Id,
    remaining,
  ];
  // List<Object?> get props => [loading, conversationId, messages];
}


