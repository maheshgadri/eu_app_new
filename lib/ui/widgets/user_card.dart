import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/connectivity_service.dart';
import '../screens/chat_screen.dart';
import '../screens/user_details_screen.dart';
import '../theme/app_theme.dart';
import 'app_states.dart';

class UserCard extends StatefulWidget {
  final User user;

  const UserCard(this.user, {super.key});

  @override
  State<UserCard> createState() => _UserCardState();
}

class _UserCardState extends State<UserCard> {
  int _photoIndex = 0;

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

  void _cyclePhoto(bool forward) {
    final total = widget.user.photos.length;
    if (total <= 1) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (forward) {
        _photoIndex = (_photoIndex + 1) % total;
      } else {
        _photoIndex = (_photoIndex - 1 + total) % total;
      }
    });
  }

  Future<void> _openChat() async {
    final connected = await ConnectivityService().checkConnection();
    if (!connected && mounted) {
      showOfflineSnackBar(context);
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
          receiverId: widget.user.id,
          receiverName: widget.user.fullname,
        ),
      ),
    );
  }

  void _openDetails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserDetailsScreen(userId: widget.user.id),
      ),
    );
  }

  Widget _vitalPill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.creamDeep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final photos = user.photos;
    final age = calculateAge(user.dob);
    final safeIndex = photos.isEmpty ? 0 : _photoIndex % photos.length;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HERO PHOTO WITH STORY BARS + LEFT/RIGHT PHOTO TAP
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: SizedBox(
              height: 390,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  photos.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: resolvePhotoUrl(photos[safeIndex].photoUrl),
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            color: AppColors.creamDeep,
                            child: const Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            color: AppColors.creamDeep,
                            child: const Center(
                              child: Icon(
                                Icons.person_outline,
                                size: 64,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.creamDeep,
                          child: const Center(
                            child: Icon(
                              Icons.person_outline,
                              size: 64,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),

                  // Tap zones for flipping photos cleanly
                  if (photos.length > 1)
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => _cyclePhoto(false),
                          ),
                        ),
                        Expanded(
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onTap: () => _cyclePhoto(true),
                          ),
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _openDetails,
                    ),

                  // Top story indicator bars
                  if (photos.length > 1)
                    Positioned(
                      top: 12,
                      left: 14,
                      right: 14,
                      child: IgnorePointer(
                        child: Row(
                          children: List.generate(photos.length, (i) {
                            final active = i == safeIndex;
                            return Expanded(
                              child: Container(
                                height: 3.5,
                                margin: EdgeInsets.only(
                                  right: i < photos.length - 1 ? 5 : 0,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),

                  // Online badge
                  Positioned(
                    top: photos.length > 1 ? 26 : 14,
                    right: 14,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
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
                                    ? Colors.greenAccent
                                    : Colors.grey[400],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              user.isOnline ? "Online" : "Offline",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Bottom dark gradient scrim + name
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: GestureDetector(
                      onTap: _openDetails,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(18, 48, 18, 16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.72),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                age > 0
                                    ? "${user.fullname}, $age"
                                    : user.fullname,
                                style: const TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                  fontFamilyFallback: AppColors.serif,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (user.isVerified)
                              const Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Icon(
                                  Icons.verified,
                                  color: AppColors.accent,
                                  size: 24,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // VITALS + ACTIONS
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (user.gender.isNotEmpty)
                      _vitalPill(Icons.person_outline, user.gender),
                    _vitalPill(
                      Icons.location_on_outlined,
                      user.country ?? "India",
                    ),
                    if (user.lookingFor != null && user.lookingFor!.isNotEmpty)
                      _vitalPill(Icons.favorite_border, user.lookingFor!),
                    if (user.maritalStatus != null &&
                        user.maritalStatus!.isNotEmpty)
                      _vitalPill(
                        Icons.auto_awesome_outlined,
                        user.maritalStatus!,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _openDetails,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text("View Profile"),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _openChat,
                        icon: const Icon(Icons.chat_bubble_outline, size: 17),
                        label: const Text("Say Hi"),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
