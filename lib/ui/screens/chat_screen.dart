import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/chat/chat_cubit.dart';
import '../../blocs/chat/chat_state.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import 'user_details_screen.dart';

class ChatScreen extends StatefulWidget {
  final int currentUserId;
  final int receiverId;
  final String receiverName;

  const ChatScreen({
    super.key,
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
  bool _loadFailed = false;
  bool _offlineError = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _chatCubit = context.read<ChatCubit>();
    _initLoad();
  }

  Future<void> _initLoad() async {
    if (mounted) {
      setState(() {
        _loadFailed = false;
        _offlineError = false;
      });
    }
    try {
      await _chatCubit!.loadChat(widget.currentUserId, widget.receiverId);
      await loadBlockStatus();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _offlineError = ConnectivityService.isNetworkError(e) ||
            ConnectivityService().isOffline.value;
      });
    }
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
    try {
      final blocked = await ApiService()
          .checkBlocked(widget.currentUserId, widget.receiverId);
      if (mounted) {
        setState(() => isBlocked = blocked);
      }
    } catch (_) {}
  }

  Future<void> _confirmAndBlock() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Block ${widget.receiverName}?"),
        content: const Text(
          "They will no longer be able to see your profile or send you messages.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Block"),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }

    try {
      await ApiService().blockUser(widget.currentUserId, widget.receiverId);
      if (!mounted) return;
      setState(() => isBlocked = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User blocked")),
      );
    } catch (e) {
      if (!mounted) return;
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not block user")),
        );
      }
    }
  }

  Future<void> _send() async {
    final text = msgController.text.trim();
    if (text.isEmpty || _sending) return;

    final connected = await ConnectivityService().checkConnection();
    if (!mounted) return;
    if (!connected) {
      showOfflineSnackBar(
        context,
        "You're offline. Message could not be sent.",
      );
      return;
    }

    setState(() => _sending = true);
    final cubit = context.read<ChatCubit>();
    try {
      await cubit.sendMessage(widget.currentUserId, text);
      msgController.clear();
    } catch (e) {
      if (!mounted) return;
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(
          context,
          "Connection lost. Message could not be sent.",
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to send message")),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UserDetailsScreen(userId: widget.receiverId),
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.creamDeep,
                child: Text(
                  widget.receiverName.isNotEmpty
                      ? widget.receiverName[0].toUpperCase()
                      : "?",
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  widget.receiverName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                    fontFamilyFallback: AppColors.serif,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'profile') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserDetailsScreen(userId: widget.receiverId),
                  ),
                );
              } else if (value == 'block') {
                _confirmAndBlock();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'profile', child: Text("View Profile")),
              PopupMenuItem(
                value: 'block',
                child: Text("Block User", style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ),
      body: _loadFailed
          ? (_offlineError
              ? NoInternetView(onRetry: _initLoad)
              : AppEmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: "Couldn't open chat",
                  subtitle: "Please try loading this conversation again.",
                  actionLabel: "Try Again",
                  onAction: _initLoad,
                ))
          : BlocConsumer<ChatCubit, ChatState>(
              listener: (context, state) {
                if (!state.loading && state.messages.isNotEmpty) {
                  _scrollToBottom();
                }
              },
              builder: (context, state) {
                if (state.loading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Column(
                  children: [
                    Expanded(
                      child: state.messages.isEmpty
                          ? const AppEmptyState(
                              icon: Icons.waving_hand_outlined,
                              title: "Say hello",
                              subtitle:
                                  "Break the ice with a friendly message.",
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 16,
                              ),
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
                                      horizontal: 15,
                                      vertical: 11,
                                    ),
                                    margin:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    constraints: BoxConstraints(
                                      maxWidth:
                                          MediaQuery.of(context).size.width *
                                              0.76,
                                    ),
                                    decoration: BoxDecoration(
                                      color: mine
                                          ? AppColors.primary
                                          : AppColors.surface,
                                      border: mine
                                          ? null
                                          : Border.all(color: AppColors.border),
                                      borderRadius: BorderRadius.only(
                                        topLeft: const Radius.circular(20),
                                        topRight: const Radius.circular(20),
                                        bottomLeft:
                                            Radius.circular(mine ? 20 : 6),
                                        bottomRight:
                                            Radius.circular(mine ? 6 : 20),
                                      ),
                                    ),
                                    child: Text(
                                      msg["message"]?.toString() ?? "",
                                      style: TextStyle(
                                        color: mine
                                            ? Colors.white
                                            : AppColors.textDark,
                                        fontSize: 15,
                                        height: 1.35,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    if (isBlocked)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        color: AppColors.creamDeep,
                        child: const Text(
                          "You cannot send messages to this user",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      SafeArea(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            border:
                                Border(top: BorderSide(color: AppColors.border)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: msgController,
                                  textInputAction: TextInputAction.send,
                                  minLines: 1,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText: "Write a message...",
                                    fillColor: AppColors.background,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                      vertical: 12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(28),
                                      borderSide: const BorderSide(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(28),
                                      borderSide: const BorderSide(
                                        color: AppColors.border,
                                      ),
                                    ),
                                  ),
                                  onSubmitted: (_) => _send(),
                                ),
                              ),
                              const SizedBox(width: 8),
                              CircleAvatar(
                                radius: 23,
                                backgroundColor: AppColors.primary,
                                child: IconButton(
                                  icon: _sending
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.send_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                  onPressed: _sending ? null : _send,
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
}
