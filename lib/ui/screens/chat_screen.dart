// Video ads disabled for launch (unlimited chat):
// import '../../services/ad_service.dart';
import '../theme/app_theme.dart';
import 'package:flutter/material.dart';

// class ChatScreen extends StatelessWidget {
//   final String receiverName;
//
//   const ChatScreen({required this.receiverName});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Chat with User $receiverName")),
//       body: const Center(
//         child: Text("Chat UI goes here"),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/chat/chat_cubit.dart';
import '../../blocs/chat/chat_state.dart';
import '../../services/api_service.dart';

class ChatScreen extends StatefulWidget {
  final int currentUserId;
  final int receiverId;
  final String receiverName;


  const ChatScreen({
    required this.currentUserId,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  ChatCubit? _chatCubit;
  bool isBlocked = false;
  @override
  void initState() {
    super.initState();

    _chatCubit = context.read<ChatCubit>();
    _chatCubit!.loadChat(
      widget.currentUserId,
      widget.receiverId,
    );

    loadBlockStatus();
  }

  @override
  void dispose() {
    _chatCubit?.leaveChat();
    _scrollController.dispose();
    msgController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }
  Future<void> loadBlockStatus() async {
    isBlocked = await ApiService()
        .checkBlocked(widget.currentUserId, widget.receiverId);

    setState(() {});
  }

  @override

  Future<void> _send() async {
    final text = msgController.text.trim();
    if (text.isEmpty) return;

    final cubit = context.read<ChatCubit>();
    try {
      await cubit.sendMessage(widget.currentUserId, text);
      msgController.clear();
    // Video ads disabled for launch (unlimited chat):
    // } on MessageLimitReached {
    //   await _offerAd();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // Video ads disabled for launch (unlimited chat):
  // /// Free messages used up -> offer a rewarded ad to unlock more.
  // Future<void> _offerAd() async {
  //   final watch = await showModalBottomSheet<bool>(
  //     context: context,
  //     backgroundColor: AppColors.surface,
  //     shape: const RoundedRectangleBorder(
  //       borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
  //     ),
  //     builder: (ctx) => Padding(
  //       padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           const Icon(Icons.lock_outline,
  //               size: 40, color: AppColors.primary),
  //           const SizedBox(height: 12),
  //           const Text(
  //             "You've used your free messages",
  //             textAlign: TextAlign.center,
  //             style: TextStyle(
  //               fontSize: 20,
  //               fontWeight: FontWeight.w700,
  //               color: AppColors.textDark,
  //               fontFamilyFallback: AppColors.serif,
  //             ),
  //           ),
  //           const SizedBox(height: 8),
  //           const Text(
  //             "Watch a short video to send 5 more messages.",
  //             textAlign: TextAlign.center,
  //             style: TextStyle(color: AppColors.textMuted),
  //           ),
  //           const SizedBox(height: 22),
  //           ElevatedButton.icon(
  //             onPressed: () => Navigator.pop(ctx, true),
  //             icon: const Icon(Icons.play_circle_outline),
  //             label: const Text("Watch video"),
  //           ),
  //           TextButton(
  //             onPressed: () => Navigator.pop(ctx, false),
  //             child: const Text("Not now"),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  //   if (watch != true || !mounted) return;
  //
  //   final cubit = context.read<ChatCubit>();
  //   final messenger = ScaffoldMessenger.of(context);
  //   final earned = await AdService.showRewardedAd();
  //   if (earned) {
  //     try {
  //       await cubit.unlockMore(widget.currentUserId);
  //       messenger.showSnackBar(
  //           const SnackBar(content: Text("5 more messages unlocked!")));
  //     } catch (_) {
  //       messenger.showSnackBar(const SnackBar(
  //           content: Text("Could not unlock messages. Try again.")));
  //     }
  //   } else {
  //     messenger.showSnackBar(const SnackBar(
  //         content: Text("Ad not available or not completed. Try again.")));
  //   }
  // }

  @override
  Widget build(BuildContext context) {

    print("currentUserId >> ${widget.currentUserId}");
    print("receiverId >> ${widget.receiverId}");

    return Scaffold(

      resizeToAvoidBottomInset: true,

      appBar: AppBar(
        title: Text("Chat with ${widget.receiverName}"),

        actions: [
          IconButton(
            icon: Icon(Icons.block),

            onPressed: () async {

              await ApiService().blockUser(
                widget.currentUserId,
                widget.receiverId,
              );

              setState(() {
                isBlocked = true;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("User blocked")),
              );
            },
          )
        ],
      ),

      body: BlocConsumer<ChatCubit, ChatState>(
        listener: (context, state) {
          if (!state.loading && state.messages.isNotEmpty) {
            _scrollToBottom();
          }
        },
        builder: (context, state) {

          if (state.loading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return Column(
            children: [

              // ================= MESSAGES =================

              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(12),

                  itemCount: state.messages.length,

                  itemBuilder: (context, index) {

                    final msg = state.messages[index];

                    final bool mine =
                        msg["sender_id"] == widget.currentUserId;

                    return Align(

                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,

                      child: Container(

                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),

                        margin: const EdgeInsets.symmetric(
                          vertical: 6,
                        ),

                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),

                        decoration: BoxDecoration(

                          color: mine
                              ? AppColors.primary
                              : AppColors.creamDeep,

                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(18),
                            topRight: const Radius.circular(18),
                            bottomLeft: Radius.circular(mine ? 18 : 4),
                            bottomRight: Radius.circular(mine ? 4 : 18),
                          ),
                        ),

                        child: Text(

                          msg["message"],

                          style: TextStyle(
                            color: mine
                                ? AppColors.background
                                : AppColors.textDark,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Video ads disabled for launch (unlimited chat):
              // // The "N free messages left" counter is hidden. We only show the
              // // banner once the user has run out, so they know how to unlock more.
              // if (!isBlocked && state.remaining <= 0)
              //   Container(
              //     width: double.infinity,
              //     color: AppColors.creamDeep,
              //     padding:
              //         const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              //     child: Text(
              //       "Watch a video to send more messages",
              //       textAlign: TextAlign.center,
              //       style: const TextStyle(
              //         color: AppColors.primary,
              //         fontSize: 12.5,
              //         fontWeight: FontWeight.w600,
              //       ),
              //     ),
              //   ),

              // ================= BLOCKED UI =================

              if (isBlocked)

                Container(
                  padding: EdgeInsets.all(14),

                  child: Text(
                    "🚫 You cannot send messages",
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )

              // ================= CHAT INPUT =================

              else

                SafeArea(
                  child: Container(

                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),

                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border(
                        top: BorderSide(color: AppColors.border),
                      ),
                    ),

                    child: Row(

                      crossAxisAlignment: CrossAxisAlignment.center,

                      children: [

                        // TEXT FIELD

                        Expanded(
                          child: TextField(

                            controller: msgController,

                            textInputAction: TextInputAction.send,

                            minLines: 1,
                            maxLines: 4,

                            decoration: InputDecoration(

                              hintText: "Type message...",

                              contentPadding:
                              EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),

                              border: OutlineInputBorder(
                                borderRadius:
                                BorderRadius.circular(30),
                              ),
                            ),

                            onSubmitted: (_) => _send(),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // SEND BUTTON

                        CircleAvatar(

                          radius: 24,

                          backgroundColor: Color(0xFF800020),

                          child: IconButton(

                            icon: const Icon(
                              Icons.send,
                              color: Colors.white,
                            ),

                            onPressed: _send,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
  // Widget build(BuildContext context) {
  //   print("currentUserId >> ${widget.currentUserId}");
  //   print("receiverId >> ${widget.receiverId}");
  //   return Scaffold(
  //     resizeToAvoidBottomInset: true,
  //     // appBar: AppBar(title: Text("Chat with ${widget.receiverName}")),
  //     appBar: AppBar(
  //       title: Text("Chat with ${widget.receiverName}"),
  //       actions: [
  //         IconButton(
  //           icon: Icon(Icons.block),
  //           onPressed: () async {
  //             await ApiService().blockUser(
  //               widget.currentUserId,
  //               widget.receiverId,
  //             );
  //
  //             setState(() {
  //               isBlocked = true;
  //             });
  //
  //             ScaffoldMessenger.of(context).showSnackBar(
  //               SnackBar(content: Text("User blocked")),
  //             );
  //           },
  //         )
  //       ],
  //     ),
  //     body: BlocBuilder<ChatCubit, ChatState>(
  //       builder: (context, state) {
  //         if (state.loading) {
  //           return const Center(child: CircularProgressIndicator());
  //         }
  //
  //         return Column(
  //           children: [
  //             Expanded(
  //               child: ListView.builder(
  //                 padding: const EdgeInsets.all(12),
  //                 itemCount: state.messages.length,
  //                 itemBuilder: (context, index) {
  //                   final msg = state.messages[index];
  //                   final bool mine =
  //                       msg["sender_id"] == widget.currentUserId;
  //
  //
  //                   return Align(
  //                     alignment:
  //                     mine ? Alignment.centerRight : Alignment.centerLeft,
  //                     child: Container(
  //                       padding: const EdgeInsets.all(10),
  //                       margin: const EdgeInsets.symmetric(vertical: 6),
  //                       decoration: BoxDecoration(
  //                         color: mine ? Color(0xFF800020) : Colors.grey.shade300,
  //                         borderRadius: BorderRadius.circular(8),
  //                       ),
  //                       child: Text(
  //                         msg["message"],
  //                         style: TextStyle(
  //                             color: mine ? Colors.white : Colors.black),
  //                       ),
  //                     ),
  //                   );
  //                 },
  //               ),
  //             ),
  //
  //             // 🔥 SHOW ACCEPT BUTTON
  //             // if (!isBlocked && state.messages.length == 1)
  //             if (!isBlocked &&
  //                 state.conversationStatus == "pending" &&
  //                 widget.currentUserId == state.user2Id)
  //               ElevatedButton(
  //                 onPressed: () async {
  //                   await ApiService().acceptRequest(
  //                     state.conversationId!,
  //                     widget.currentUserId,
  //                   );
  //
  //                   // ✅ UPDATE BLOC STATE
  //                   context.read<ChatCubit>().emit(
  //                     state.copyWith(
  //                       conversationStatus: "accepted",
  //                     ),
  //                   );
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(content: Text("Request Accepted")),
  //                   );
  //
  //                   setState(() {});
  //                 },
  //                 child: Text("Accept Chat Request"),
  //               ),
  //             // ---- INPUT BOX ----
  //         if (isBlocked)
  //         Container(
  //         padding: EdgeInsets.all(12),
  //         child: Text(
  //         "🚫 You cannot send messages",
  //         style: TextStyle(color: Colors.red),
  //         ),
  //         )
  //         else
  //         Padding(
  //         padding: const EdgeInsets.all(10),
  //         child: Row(
  //         children: [
  //         Expanded(
  //         child: TextField(
  //         controller: msgController,
  //         ),
  //         ),
  //         // IconButton(
  //         // icon: Icon(Icons.send),
  //         // onPressed: () {
  //         // final text = msgController.text.trim();
  //         // if (text.isNotEmpty) {
  //         // context.read<ChatCubit>().sendMessage(
  //         // widget.currentUserId, text);
  //         // }
  //         // },
  //         // )
  //           IconButton(
  //             icon: Icon(Icons.send),
  //             onPressed: () async {
  //               final text = msgController.text.trim();
  //
  //               if (text.isNotEmpty) {
  //                 try {
  //                   await context.read<ChatCubit>().sendMessage(
  //                     widget.currentUserId,
  //                     text,
  //                   );
  //
  //                   msgController.clear();
  //
  //                 } catch (e) {
  //                   ScaffoldMessenger.of(context).showSnackBar(
  //                     SnackBar(content: Text(e.toString())),
  //                   );
  //                 }
  //               }
  //             },
  //           ),
  //         ],
  //         ),
  //         ),
  //             // Padding(
  //             //   padding: const EdgeInsets.all(10),
  //             //   child: Row(
  //             //     children: [
  //             //       Expanded(
  //             //         child: TextField(
  //             //           controller: msgController,
  //             //           decoration: InputDecoration(
  //             //             hintText: "Type message...",
  //             //             border: OutlineInputBorder(
  //             //               borderRadius: BorderRadius.circular(8),
  //             //             ),
  //             //           ),
  //             //         ),
  //             //       ),
  //             //       const SizedBox(width: 8),
  //             //
  //             //       // SEND BUTTON
  //             //       IconButton(
  //             //         icon: const Icon(Icons.send, color: Color(0xFF800020)),
  //             //         onPressed: () {
  //             //           final text = msgController.text.trim();
  //             //           if (text.isNotEmpty) {
  //             //             context
  //             //                 .read<ChatCubit>()
  //             //                 .sendMessage(widget.currentUserId, text);
  //             //             msgController.clear();
  //             //           }
  //             //         },
  //             //       )
  //             //     ],
  //             //   ),
  //             // )
  //           ],
  //         );
  //       },
  //     ),
  //   );
  // }
}
