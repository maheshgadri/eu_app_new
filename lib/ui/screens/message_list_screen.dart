import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/constants.dart';
import '../../models/user.dart';
import '../../models/user_photo.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import 'chat_screen.dart';

class MessagesListScreen extends StatefulWidget {
  final int? userId;
  final bool embedded;
  final VoidCallback? onMessagesChanged;

  const MessagesListScreen({
    super.key,
    this.userId,
    this.embedded = false,
    this.onMessagesChanged,
  });

  @override
  State<MessagesListScreen> createState() => _MessagesListScreenState();
}

class _MessagesListScreenState extends State<MessagesListScreen> {
  int userId = 0;
  List<Map<String, dynamic>> _chats = [];
  bool _loading = true;
  bool _hasError = false;
  bool _isOfflineError = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      loadUserAndFetchChats();
    }
  }

  Future<void> loadUserAndFetchChats() async {
    if (widget.userId != null) {
      userId = widget.userId!;
    } else {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg != null && arg is int) {
        userId = arg;
      } else {
        final prefs = await SharedPreferences.getInstance();
        userId = prefs.getInt('userId') ?? 0;
      }
    }

    if (mounted) {
      setState(() {
        _loading = true;
        _hasError = false;
        _isOfflineError = false;
      });
    }

    try {
      final res = await ApiService().get("/api/inbox/$userId");
      if (!mounted) return;
      final list = res.data == null
          ? <Map<String, dynamic>>[]
          : List<Map<String, dynamic>>.from(res.data);
      setState(() {
        _chats = list;
        _loading = false;
      });
      widget.onMessagesChanged?.call();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasError = true;
        _isOfflineError = ConnectivityService.isNetworkError(e) ||
            ConnectivityService().isOffline.value;
      });
    }
  }

  Widget _buildBody() {
    if (_loading) return const ListSkeleton();

    if (_hasError) {
      if (_isOfflineError) {
        return NoInternetView(onRetry: loadUserAndFetchChats);
      }
      return AppEmptyState(
        icon: Icons.chat_bubble_outline,
        title: "Couldn't load messages",
        subtitle: "Something went wrong while fetching your conversations.",
        actionLabel: "Try Again",
        onAction: loadUserAndFetchChats,
      );
    }

    if (_chats.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: loadUserAndFetchChats,
        child: ListView(
          children: const [
            SizedBox(height: 110),
            AppEmptyState(
              icon: Icons.forum_outlined,
              title: "No conversations yet",
              subtitle:
                  "Explore Discover and tap Say Hi on someone’s profile to start chatting.",
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: loadUserAndFetchChats,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _chats.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final chat = _chats[i];
          final userMap = chat['user'] ?? {};

          final userObj = User(
            id: userMap['id'] ?? 0,
            fullname: userMap['fullname'] ?? "",
            email: userMap['email'] ?? "",
            gender: userMap['gender'] ?? "",
            dob: userMap['dob'] ?? "",
            isVerified:
                userMap['is_verified'] == true || userMap['is_verified'] == 1,
            isOnline: userMap['is_online'] == true || userMap['is_online'] == 1,
            lastSeen: userMap['last_seen'],
            photos: (userMap['photos'] as List? ?? [])
                .map((p) => UserPhoto.fromJson(p))
                .toList(),
          );

          final lastMessage = chat['lastMessage'] ?? "";
          final time = chat['time'] ?? "";
          final unreadCount =
              int.tryParse(chat['unreadCount']?.toString() ?? '0') ?? 0;

          return Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: unreadCount > 0
                    ? AppColors.primary.withValues(alpha: 0.35)
                    : AppColors.border,
              ),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              leading: Stack(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: AppColors.creamDeep,
                    backgroundImage: (userObj.photos.isNotEmpty &&
                            userObj.photos[0].photoUrl.isNotEmpty)
                        ? CachedNetworkImageProvider(
                            resolvePhotoUrl(userObj.photos[0].photoUrl),
                          )
                        : const AssetImage("assets/default_user.png")
                            as ImageProvider,
                  ),
                  if (userObj.isOnline)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      userObj.fullname.isNotEmpty
                          ? userObj.fullname
                          : "Member",
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textDark,
                        fontWeight:
                            unreadCount > 0 ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (userObj.isVerified)
                    const Padding(
                      padding: EdgeInsets.only(left: 4),
                      child: Icon(
                        Icons.verified,
                        color: AppColors.accent,
                        size: 16,
                      ),
                    ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: unreadCount > 0
                        ? AppColors.textDark
                        : AppColors.textMuted,
                    fontWeight:
                        unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (unreadCount > 0) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        unreadCount > 99 ? '99+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(
                      currentUserId: userId,
                      receiverId: userObj.id,
                      receiverName: userObj.fullname,
                    ),
                  ),
                ).then((_) => loadUserAndFetchChats());
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: const Text("Messages"),
      ),
      body: _buildBody(),
    );
  }
}
