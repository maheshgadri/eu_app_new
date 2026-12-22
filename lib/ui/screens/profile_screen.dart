import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../blocs/chat/chat_cubit.dart';
import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../../services/socket_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';

class ProfileScreen extends StatefulWidget {
  final int? userId;
  final bool embedded;

  const ProfileScreen({super.key, this.userId, this.embedded = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int? _userId;
  User? _user;
  bool _loading = true;
  bool _hasError = false;
  bool _isOfflineError = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _loadProfile();
    }
  }

  Future<void> _loadProfile() async {
    if (widget.userId != null) {
      _userId = widget.userId;
    } else {
      final arg = ModalRoute.of(context)?.settings.arguments;
      if (arg is int) {
        _userId = arg;
      } else {
        final prefs = await SharedPreferences.getInstance();
        _userId = prefs.getInt('userId') ?? 1;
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
      final res = await ApiService().get('/api/users/$_userId');
      final user = User.fromJson(Map<String, dynamic>.from(res.data));
      if (!mounted) return;
      setState(() {
        _user = user;
        _loading = false;
      });

      if (user.photos.isEmpty && !widget.embedded) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.pushReplacementNamed(
              context,
              '/upload',
              arguments: {'userId': _userId, 'onboarding': false},
            );
          }
        });
      }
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

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");
    await prefs.remove("userId");

    SocketService().disconnect();
    if (mounted) {
      context.read<ChatCubit>().disconnectSocket();
    }

    try {
      await FirebaseAuth.instance.signOut();
      await GoogleSignIn().signOut();
    } catch (_) {}

    ApiService().dio.options.headers.remove("Authorization");
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  Future<void> _confirmDeleteAccount() async {
    if (_userId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Account?"),
        content: const Text(
          "This will permanently delete your profile, photos, and messages.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final connected = await ConnectivityService().checkConnection();
    if (!connected) {
      if (mounted) showOfflineSnackBar(context);
      return;
    }

    try {
      await ApiService().delete('/api/users/$_userId');
      await _logout();
    } catch (e) {
      if (!mounted) return;
      if (ConnectivityService.isNetworkError(e)) {
        showOfflineSnackBar(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Could not delete account")),
        );
      }
    }
  }

  void _openSettingsSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text("Help & Support"),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, '/help');
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text("Privacy Policy"),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, '/privacy-policy');
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(ctx);
                _logout();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text(
                "Delete Account",
                style: TextStyle(color: Colors.red),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDeleteAccount();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppColors.primary),
          const SizedBox(width: 12),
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

  @override
  Widget build(BuildContext context) {
    final user = _user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.embedded,
        title: const Text("Profile"),
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: "Edit Profile",
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/edit-profile',
                  arguments: user,
                ).then((updated) {
                  if (updated == true) _loadProfile();
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: "Settings",
            onPressed: _openSettingsSheet,
          ),
        ],
      ),
      body: _loading
          ? const FeedSkeletonCard()
          : _hasError
              ? (_isOfflineError
                  ? NoInternetView(onRetry: _loadProfile)
                  : AppEmptyState(
                      icon: Icons.person_off_outlined,
                      title: "Couldn't load profile",
                      subtitle: "Please try again in a moment.",
                      actionLabel: "Retry",
                      onAction: _loadProfile,
                    ))
              : user == null
                  ? const SizedBox.shrink()
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _loadProfile,
                      child: ListView(
                        padding: const EdgeInsets.all(18),
                        children: [
                          // HERO AVATAR HEADER
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 36,
                                  backgroundColor: AppColors.creamDeep,
                                  backgroundImage: user.photos.isNotEmpty
                                      ? CachedNetworkImageProvider(
                                          resolvePhotoUrl(
                                            user.photos.first.photoUrl,
                                          ),
                                        )
                                      : const AssetImage(
                                          "assets/default_user.png",
                                        ) as ImageProvider,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              user.fullname,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.textDark,
                                                fontFamilyFallback:
                                                    AppColors.serif,
                                              ),
                                            ),
                                          ),
                                          if (user.isVerified)
                                            const Icon(
                                              Icons.verified,
                                              color: AppColors.accent,
                                              size: 22,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "${calculateAge(user.dob)} yrs • ${user.country ?? 'India'}",
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 13.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (!user.isVerified) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.creamDeep,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.accent),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.verified_user_outlined,
                                    color: AppColors.primary,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Verify your profile",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textDark,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          "Complete selfie check to appear in Discover.",
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/selfie-verification',
                                        arguments: _userId,
                                      ).then((verified) {
                                        if (verified == true) _loadProfile();
                                      });
                                    },
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                      ),
                                    ),
                                    child: const Text("Verify"),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const SizedBox(height: 18),

                          // PHOTOS SECTION
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Photos",
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/upload',
                                    arguments: {
                                      'userId': _userId,
                                      'onboarding': false,
                                    },
                                  ).then((_) => _loadProfile());
                                },
                                icon: const Icon(Icons.add_a_photo_outlined,
                                    size: 16),
                                label: const Text("Add"),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          user.photos.isEmpty
                              ? const AppEmptyState(
                                  icon: Icons.photo_library_outlined,
                                  title: "No photos uploaded",
                                  subtitle: "Add photos to complete your card.",
                                )
                              : GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: user.photos.length,
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                                  itemBuilder: (context, index) {
                                    final photo = user.photos[index];
                                    return ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: CachedNetworkImage(
                                        imageUrl: resolvePhotoUrl(
                                          photo.photoUrl,
                                        ),
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => Container(
                                          color: AppColors.creamDeep,
                                          child: const Icon(
                                            Icons.broken_image_outlined,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),

                          const SizedBox(height: 18),

                          // DETAILS CARD
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                _infoRow(
                                  Icons.cake_outlined,
                                  "Age",
                                  "${calculateAge(user.dob)} Yrs",
                                ),
                                const Divider(height: 1),
                                _infoRow(
                                  Icons.location_on_outlined,
                                  "Country",
                                  user.country ?? 'India',
                                ),
                                const Divider(height: 1),
                                _infoRow(
                                  Icons.height_rounded,
                                  "Height",
                                  user.height != null
                                      ? '${user.height} cm'
                                      : 'Not specified',
                                ),
                                const Divider(height: 1),
                                _infoRow(
                                  Icons.monitor_weight_outlined,
                                  "Weight",
                                  user.weight != null
                                      ? '${user.weight} kg'
                                      : 'Not specified',
                                ),
                                if (user.lookingFor?.isNotEmpty == true) ...[
                                  const Divider(height: 1),
                                  _infoRow(
                                    Icons.favorite_border,
                                    "Looking For",
                                    user.lookingFor!,
                                  ),
                                ],
                                if (user.jobTitle?.isNotEmpty == true) ...[
                                  const Divider(height: 1),
                                  _infoRow(
                                    Icons.work_outline,
                                    "Job",
                                    user.jobTitle!,
                                  ),
                                ],
                                if (user.about?.isNotEmpty == true) ...[
                                  const Divider(height: 1),
                                  _infoRow(
                                    Icons.notes_rounded,
                                    "About",
                                    user.about!,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
    );
  }
}
