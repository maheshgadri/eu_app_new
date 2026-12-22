import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../blocs/chat/chat_cubit.dart';
import '../../blocs/feed/feed_bloc.dart';
import '../../blocs/feed/feed_event.dart';
import '../../blocs/feed/feed_state.dart';
import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/socket_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../widgets/user_card.dart';
import 'filter_screen.dart';
import 'message_list_screen.dart';
import 'profile_screen.dart';
import 'visited_users_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  int userId = 1;
  int visitCount = 0;
  int messageCount = 0;
  int _tabIndex = 0;
  bool _filtered = false;
  late Future<User> _loggedInUserFuture;

  bool _isLoaded = false;

  void _onUserStatus(Map<String, dynamic> data) {
    if (!mounted) return;
    final uid = int.tryParse(data['userId']?.toString() ?? '');
    if (uid == null) return;
    final isOnline =
        data['is_online'] == true || data['is_online']?.toString() == '1';
    final lastSeen = data['last_seen']?.toString();

    context.read<FeedBloc>().add(
          UserStatusUpdated(
            userId: uid,
            isOnline: isOnline,
            lastSeen: lastSeen,
          ),
        );
  }

  void _onNewMessageNotification(Map<String, dynamic> data) {
    if (!mounted) return;
    loadMessageCount();
  }

  @override
  void dispose() {
    SocketService().removeStatusListener(_onUserStatus);
    SocketService().removeMessageListener(_onNewMessageNotification);
    super.dispose();
  }

  @override
  void didChangeDependencies() async {
    super.didChangeDependencies();

    if (_isLoaded) return;

    final arg = ModalRoute.of(context)?.settings.arguments;

    if (arg != null && arg is int) {
      userId = arg;
    } else {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 1;
    }

    if (!mounted) return;

    SocketService().addStatusListener(_onUserStatus);
    SocketService().addMessageListener(_onNewMessageNotification);
    SocketService().connect(userId);

    context.read<FeedBloc>().add(LoadFeed(userId));

    setState(() {
      _loggedInUserFuture = fetchLoggedInUser(userId);
      _isLoaded = true;
    });
    loadVisitCount();
    loadMessageCount();
  }

  Future<void> loadVisitCount() async {
    try {
      final res = await ApiService().get(
        "/api/profile-visits/unread-count/$userId",
      );
      if (!mounted) return;
      setState(() {
        visitCount = res.data["count"] ?? 0;
      });
    } catch (_) {}
  }

  Future<void> loadMessageCount() async {
    try {
      final res = await ApiService().get(
        "/api/inbox/unread-count/$userId",
      );
      if (!mounted) return;
      setState(() {
        messageCount = res.data["count"] ?? 0;
      });
    } catch (_) {}
  }

  Future<User> fetchLoggedInUser(int id) async {
    final res = await ApiService().get('/api/users/$id');
    return User.fromJson(res.data);
  }

  Future<void> _refreshAll() async {
    setState(() => _filtered = false);
    context.read<FeedBloc>().add(LoadFeed(userId));
    await Future.wait([loadVisitCount(), loadMessageCount()]);
  }

  Future<void> applyFilters(Map<String, dynamic> filters) async {
    if (filters['ageRange'] == null || filters['lookingFor'] == null) {
      return;
    }

    final minAge = filters['ageRange'].start.round();
    final maxAge = filters['ageRange'].end.round();
    final lookingFor = filters['lookingFor'].toString();
    final onlineOnly = filters['onlineOnly'] ?? false;

    try {
      final res = await ApiService().get(
        '/api/feed/filter',
        queryParameters: {
          'minAge': minAge,
          'maxAge': maxAge,
          'lookingFor': lookingFor,
          'excludeUserId': userId,
          'onlineOnly': onlineOnly,
        },
      );

      final usersData = res.data['users'] as List;
      List<User> filteredUsers =
          usersData.map((u) => User.fromJson(u)).toList();

      if (onlineOnly == true) {
        filteredUsers =
            filteredUsers.where((user) => user.isOnline == true).toList();
      }

      if (!mounted) return;
      setState(() => _filtered = true);
      context.read<FeedBloc>().add(UpdateFilteredFeed(filteredUsers));
    } catch (e) {
      if (!mounted) return;
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to fetch filtered users")),
        );
      }
    }
  }

  Widget _buildDiscoverTab() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: const Text(
          "Discover",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            fontFamilyFallback: AppColors.serif,
          ),
        ),
        actions: [
          if (_filtered)
            TextButton(
              onPressed: _refreshAll,
              child: const Text("Clear"),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.creamDeep,
                borderRadius: BorderRadius.circular(14),
              ),
              child: IconButton(
                icon: const Icon(Icons.tune_rounded, color: AppColors.primary),
                onPressed: () async {
                  final filters = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FilterScreen()),
                  );
                  if (filters != null) {
                    applyFilters(filters);
                  }
                },
              ),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(context),
      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (ctx, state) {
          if (state is FeedLoading || state is FeedInitial) {
            return const FeedSkeletonCard();
          }

          if (state is FeedFailure) {
            final offline = ConnectivityService.isNetworkError(state.error) ||
                ConnectivityService().isOffline.value;
            if (offline) {
              return NoInternetView(onRetry: _refreshAll);
            }
            return AppEmptyState(
              icon: Icons.error_outline,
              title: "Couldn't load Discover",
              subtitle: "Something went wrong while fetching profiles.",
              actionLabel: "Try Again",
              onAction: _refreshAll,
            );
          }

          if (state is FeedLoaded) {
            final users = state.users;

            if (users.isEmpty) {
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _refreshAll,
                child: ListView(
                  children: [
                    const SizedBox(height: 90),
                    AppEmptyState(
                      icon: Icons.explore_outlined,
                      title: _filtered
                          ? "No matches for these filters"
                          : "No profiles right now",
                      subtitle: _filtered
                          ? "Try widening your age range or clearing filters."
                          : "Pull to refresh or check back shortly.",
                      actionLabel: _filtered ? "Reset Filters" : "Refresh",
                      onAction: _refreshAll,
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _refreshAll,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                separatorBuilder: (_, __) => const SizedBox(height: 18),
                itemCount: users.length,
                itemBuilder: (_, i) => UserCard(users[i]),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _badgeIcon(IconData icon, int count) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (count > 0)
          Positioned(
            right: -8,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1.2),
              ),
              child: Text(
                count > 99 ? '99+' : count.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: FeedSkeletonCard(),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildDiscoverTab(),
          VisitedUsersScreen(
            userId: userId,
            embedded: true,
            onVisitedCleared: () {
              if (mounted && visitCount != 0) {
                setState(() => visitCount = 0);
              }
            },
          ),
          MessagesListScreen(
            userId: userId,
            embedded: true,
            onMessagesChanged: loadMessageCount,
          ),
          ProfileScreen(
            userId: userId,
            embedded: true,
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tabIndex,
          onTap: (index) {
            setState(() => _tabIndex = index);
            if (index == 1) {
              loadVisitCount();
            } else if (index == 2) {
              loadMessageCount();
            }
          },
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore_rounded),
              label: "Discover",
            ),
            BottomNavigationBarItem(
              icon: _badgeIcon(Icons.visibility_outlined, visitCount),
              activeIcon: _badgeIcon(Icons.visibility_rounded, visitCount),
              label: "Visitors",
            ),
            BottomNavigationBarItem(
              icon: _badgeIcon(Icons.chat_bubble_outline, messageCount),
              activeIcon: _badgeIcon(Icons.chat_bubble_rounded, messageCount),
              label: "Messages",
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: FutureBuilder<User>(
        future: _loggedInUserFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return NoInternetView(
              onRetry: () {
                setState(() {
                  _loggedInUserFuture = fetchLoggedInUser(userId);
                });
              },
            );
          }

          final loggedUser = snapshot.data!;

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                    decoration: const BoxDecoration(gradient: AppColors.gradient),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 34,
                              backgroundColor: Colors.white,
                              child: CircleAvatar(
                                radius: 31,
                                backgroundImage: (loggedUser.photos.isNotEmpty &&
                                        loggedUser
                                            .photos.first.photoUrl.isNotEmpty)
                                    ? CachedNetworkImageProvider(
                                        resolvePhotoUrl(
                                          loggedUser.photos.first.photoUrl,
                                        ),
                                      )
                                    : const AssetImage(
                                        "assets/default_user.png",
                                      ) as ImageProvider,
                              ),
                            ),
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: Container(
                                width: 15,
                                height: 15,
                                decoration: BoxDecoration(
                                  color: loggedUser.isOnline
                                      ? Colors.green
                                      : Colors.grey,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                loggedUser.fullname,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  fontFamilyFallback: AppColors.serif,
                                ),
                              ),
                            ),
                            if (loggedUser.isVerified)
                              const Icon(
                                Icons.verified,
                                color: AppColors.accent,
                                size: 20,
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          loggedUser.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _drawerTile(
                    icon: Icons.person_outline,
                    title: "Profile",
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _tabIndex = 3);
                    },
                  ),
                  _drawerTile(
                    icon: Icons.chat_bubble_outline,
                    title: "Messages",
                    badgeCount: messageCount,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _tabIndex = 2);
                      loadMessageCount();
                    },
                  ),
                  _drawerTile(
                    icon: Icons.visibility_outlined,
                    title: "Visited My Page",
                    badgeCount: visitCount,
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _tabIndex = 1);
                      loadVisitCount();
                    },
                  ),
                  _drawerTile(
                    icon: Icons.help_outline,
                    title: "Help & Support",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/help');
                    },
                  ),
                  _drawerTile(
                    icon: Icons.privacy_tip_outlined,
                    title: "Privacy Policy",
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/privacy-policy');
                    },
                  ),
                  const Divider(height: 24, indent: 16, endIndent: 16),
                  _drawerTile(
                    icon: Icons.logout,
                    title: "Logout",
                    iconColor: Colors.red,
                    onTap: () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.remove("token");
                      await prefs.remove("userId");

                      SocketService().disconnect();
                      if (context.mounted) {
                        context.read<ChatCubit>().disconnectSocket();
                      }

                      try {
                        await FirebaseAuth.instance.signOut();
                        await GoogleSignIn().signOut();
                      } catch (_) {}

                      ApiService().dio.options.headers.remove("Authorization");
                      if (!context.mounted) return;
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (_) => false,
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _drawerTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppColors.primary,
    int badgeCount = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15.5,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                if (badgeCount > 0)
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
                      badgeCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
