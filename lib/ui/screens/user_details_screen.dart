import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../blocs/user_details/user_details_bloc.dart';
import '../../blocs/user_details/user_details_event.dart';
import '../../blocs/user_details/user_details_state.dart';
import '../../repositories/user_repository.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';
import '../widgets/photo_carousel.dart';
import 'chat_screen.dart';

class UserDetailsScreen extends StatefulWidget {
  final int userId;
  const UserDetailsScreen({super.key, required this.userId});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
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

  @override
  void initState() {
    super.initState();
    addProfileVisit();
  }

  Future<void> addProfileVisit() async {
    try {
      final viewedUserId = widget.userId;
      final prefs = await SharedPreferences.getInstance();
      final currentUserId = prefs.getInt("userId") ?? 0;

      if (viewedUserId == currentUserId || currentUserId == 0) return;

      await ApiService().post(
        "/api/profile-visits/add",
        data: {
          "profile_user_id": viewedUserId,
          "visitor_id": currentUserId,
        },
      );
    } catch (_) {}
  }

  Future<void> _startChat(int receiverId, String receiverName) async {
    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final currentUserId = prefs.getInt('userId');
    if (!mounted || currentUserId == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          currentUserId: currentUserId,
          receiverId: receiverId,
          receiverName: receiverName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          UserDetailsBloc(UserRepository())..add(LoadUserDetails(widget.userId)),
      child: BlocBuilder<UserDetailsBloc, UserDetailsState>(
        builder: (context, state) {
          if (state is UserDetailsLoading) {
            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(title: const Text("Profile")),
              body: const FeedSkeletonCard(),
            );
          }

          if (state is UserDetailsError) {
            retry() => context
                .read<UserDetailsBloc>()
                .add(LoadUserDetails(widget.userId));
            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(title: const Text("Profile")),
              body: state.message == "offline" ||
                      ConnectivityService().isOffline.value
                  ? NoInternetView(onRetry: retry)
                  : AppEmptyState(
                      icon: Icons.person_off_outlined,
                      title: "Couldn't load profile",
                      subtitle:
                          "Something went wrong while loading this profile.",
                      actionLabel: "Try Again",
                      onAction: retry,
                    ),
            );
          }

          if (state is UserDetailsLoaded) {
            final user = state.user;
            final photos = user.photos.map((p) => p.photoUrl).toList();
            final age = calculateAge(user.dob);

            return Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                title: Text(user.fullname),
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.creamDeep,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: user.isOnline
                                    ? Colors.green
                                    : AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              user.isOnline ? "Online" : "Offline",
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              bottomNavigationBar: SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => _startChat(user.id, user.fullname),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text("Start Conversation"),
                  ),
                ),
              ),
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhotoCarousel(photos: photos),

                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  age > 0
                                      ? "${user.fullname}, $age"
                                      : user.fullname,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textDark,
                                    fontFamilyFallback: AppColors.serif,
                                  ),
                                ),
                              ),
                              if (user.isVerified)
                                const Icon(
                                  Icons.verified,
                                  color: AppColors.accent,
                                  size: 26,
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (user.gender.isNotEmpty)
                                _buildProfileChip(
                                  Icons.person_outline,
                                  user.gender,
                                ),
                              _buildProfileChip(
                                Icons.location_on_outlined,
                                user.country ?? "India",
                              ),
                              if (user.lookingFor?.trim().isNotEmpty == true)
                                _buildProfileChip(
                                  Icons.favorite_border,
                                  user.lookingFor!,
                                ),
                              if (user.maritalStatus?.trim().isNotEmpty == true)
                                _buildProfileChip(
                                  Icons.auto_awesome_outlined,
                                  user.maritalStatus!,
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),

                          if (user.about?.trim().isNotEmpty == true) ...[
                            _promptCard(
                              label: "ABOUT ME",
                              body: user.about!,
                              isSerif: true,
                            ),
                            const SizedBox(height: 14),
                          ],

                          if (user.relationshipGoal?.trim().isNotEmpty ==
                              true) ...[
                            _promptCard(
                              label: "RELATIONSHIP GOAL",
                              body: user.relationshipGoal!,
                              isSerif: true,
                            ),
                            const SizedBox(height: 14),
                          ],

                          if (user.jobTitle?.trim().isNotEmpty == true ||
                              user.education?.trim().isNotEmpty == true) ...[
                            _sectionCard(
                              title: "Work & Education",
                              icon: Icons.work_outline,
                              children: [
                                if (user.jobTitle?.trim().isNotEmpty == true)
                                  _detailRow("Role", user.jobTitle!),
                                if (user.education?.trim().isNotEmpty == true)
                                  _detailRow("Education", user.education!),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],

                          if (user.hobbies?.trim().isNotEmpty == true ||
                              user.interests?.trim().isNotEmpty == true) ...[
                            _sectionCard(
                              title: "Hobbies & Interests",
                              icon: Icons.interests_outlined,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    ...?user.hobbies
                                        ?.split(',')
                                        .map((e) => e.trim())
                                        .where((e) => e.isNotEmpty)
                                        .map(_tagChip),
                                    ...?user.interests
                                        ?.split(',')
                                        .map((e) => e.trim())
                                        .where((e) => e.isNotEmpty)
                                        .map(_tagChip),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                          ],

                          if (user.height != null ||
                              user.weight != null ||
                              user.smoking != null ||
                              user.drinking != null) ...[
                            _sectionCard(
                              title: "Vitals & Lifestyle",
                              icon: Icons.spa_outlined,
                              children: [
                                if (user.height != null)
                                  _detailRow("Height", "${user.height} cm"),
                                if (user.weight != null)
                                  _detailRow("Weight", "${user.weight} kg"),
                                if (user.smoking?.trim().isNotEmpty == true)
                                  _detailRow("Smoking", user.smoking!),
                                if (user.drinking?.trim().isNotEmpty == true)
                                  _detailRow("Drinking", user.drinking!),
                              ],
                            ),
                            const SizedBox(height: 20),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text("Profile")),
            body: const Center(child: Text("Something went wrong")),
          );
        },
      ),
    );
  }

  Widget _promptCard({
    required String label,
    required String body,
    bool isSerif = false,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.9,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: TextStyle(
              fontSize: isSerif ? 19 : 15.5,
              height: 1.4,
              fontWeight: isSerif ? FontWeight.w600 : FontWeight.w500,
              color: AppColors.textDark,
              fontFamilyFallback: isSerif ? AppColors.serif : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tagChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.creamDeep,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildProfileChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
