import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import 'user_details_screen.dart';

class VisitedUsersScreen extends StatefulWidget {
  final int userId;
  final bool embedded;
  final VoidCallback? onVisitedCleared;

  const VisitedUsersScreen({
    super.key,
    required this.userId,
    this.embedded = false,
    this.onVisitedCleared,
  });

  @override
  State<VisitedUsersScreen> createState() => _VisitedUsersScreenState();
}

class _VisitedUsersScreenState extends State<VisitedUsersScreen> {
  List dynamicVisits = [];
  bool loading = true;
  bool hasError = false;
  bool isOfflineError = false;

  @override
  void initState() {
    super.initState();
    loadVisits();
  }

  Future<void> loadVisits() async {
    if (mounted) {
      setState(() {
        loading = true;
        hasError = false;
        isOfflineError = false;
      });
    }
    try {
      final res = await ApiService().get(
        "/api/profile-visits/${widget.userId}",
      );
      if (!mounted) return;
      setState(() {
        dynamicVisits = res.data ?? [];
        loading = false;
      });
      if (dynamicVisits.isNotEmpty) {
        ApiService()
            .put("/api/profile-visits/mark-seen/${widget.userId}")
            .then((_) => widget.onVisitedCleared?.call(), onError: (_) {});
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        hasError = true;
        isOfflineError = ConnectivityService.isNetworkError(e) ||
            ConnectivityService().isOffline.value;
      });
    }
  }

  int calculateAge(String dob) {
    try {
      final birthDate = DateTime.parse(dob);
      final today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (_) {
      return 0;
    }
  }

  String timeAgo(String? dateStr) {
    if (dateStr == null) return "Just now";
    try {
      final visitTime = DateTime.parse(dateStr).toLocal();
      final diff = DateTime.now().difference(visitTime);
      if (diff.inMinutes < 1) return "Just now";
      if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
      if (diff.inHours < 24) return "${diff.inHours}h ago";
      return "${diff.inDays}d ago";
    } catch (_) {
      return "Recently";
    }
  }

  Widget _buildBody() {
    if (loading) return const ListSkeleton();

    if (hasError) {
      if (isOfflineError) {
        return NoInternetView(onRetry: loadVisits);
      }
      return AppEmptyState(
        icon: Icons.error_outline,
        title: "Couldn't load visitors",
        subtitle: "Please try again in a moment.",
        actionLabel: "Retry",
        onAction: loadVisits,
      );
    }

    if (dynamicVisits.isEmpty) {
      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: loadVisits,
        child: ListView(
          children: const [
            SizedBox(height: 110),
            AppEmptyState(
              icon: Icons.visibility_outlined,
              title: "No visitors yet",
              subtitle:
                  "When someone views your profile, they’ll show up right here.",
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: loadVisits,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: dynamicVisits.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = dynamicVisits[index];
          if (item["visitor"] == null) return const SizedBox.shrink();

          final User visitor =
              User.fromJson(Map<String, dynamic>.from(item["visitor"]));
          final String? photoUrl =
              visitor.photos.isNotEmpty ? visitor.photos.first.photoUrl : null;
          final age = calculateAge(visitor.dob);

          return Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
            ),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              leading: Stack(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: AppColors.creamDeep,
                    backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                        ? CachedNetworkImageProvider(resolvePhotoUrl(photoUrl))
                        : const AssetImage("assets/default_user.png")
                            as ImageProvider,
                  ),
                  if (visitor.isOnline)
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
                      visitor.fullname.isNotEmpty
                          ? (age > 0
                              ? "${visitor.fullname}, $age"
                              : visitor.fullname)
                          : "Member",
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  if (visitor.isVerified)
                    const Icon(
                      Icons.verified,
                      color: AppColors.accent,
                      size: 18,
                    ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        "${visitor.country ?? 'India'} • ${timeAgo(item['createdAt'])}",
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textMuted,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserDetailsScreen(userId: visitor.id),
                  ),
                );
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
        title: const Text("Visited My Page"),
      ),
      body: _buildBody(),
    );
  }
}
