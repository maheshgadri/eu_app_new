import '../theme/app_theme.dart';
import 'package:flutter/material.dart';
import '../../common/constants.dart';
import '../screens/user_details_screen.dart';
import '../widgets/photo_carousel.dart';
import '../../models/user.dart';

// class UserCard extends StatelessWidget {
//   final User user;
//   UserCard(this.user);
//   @override Widget build(BuildContext context) {
//     final photos = user.photos.map((p)=>p.photoUrl).toList();
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Column(children: [
//         PhotoCarousel(photos: photos),
//         ListTile(
//           title: Text(user.fullname),
//           subtitle: Text("${user.gender} • ${user.dob}"),
//         ),
//       ]),
//     );
//   }
// }
// class UserCard extends StatelessWidget {
//   final User user;
//   UserCard(this.user);
//
//   int calculateAge(String dob) {
//     final birthDate = DateTime.parse(dob);
//     final today = DateTime.now();
//
//     int age = today.year - birthDate.year;
//
//     if (today.month < birthDate.month ||
//         (today.month == birthDate.month && today.day < birthDate.day)) {
//       age--;
//     }
//
//     return age;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final photos = user.photos.map((p) => p.photoUrl).toList();
//     final age = calculateAge(user.dob);
//
//     return Card(
//       margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Column(
//         children: [
//           PhotoCarousel(photos: photos),
//           ListTile(
//             title: Text(user.fullname),
//             subtitle: Text("${user.gender} • $age years"),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class UserCard extends StatelessWidget {
//   final User user;
//   UserCard(this.user);
//
//   int calculateAge(String dob) {
//     final birthDate = DateTime.parse(dob);
//     final today = DateTime.now();
//     int age = today.year - birthDate.year;
//
//     if (today.month < birthDate.month ||
//         (today.month == birthDate.month && today.day < birthDate.day)) {
//       age--;
//     }
//     return age;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final photos = user.photos.map((p) => p.photoUrl).toList();
//     final age = calculateAge(user.dob);
//
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (_) => UserDetailsScreen(userId: user.id),
//           ),
//         );
//       },
//       child: Card(
//         margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Column(
//           children: [
//             PhotoCarousel(photos: photos),
//             ListTile(
//               title: Text(user.fullname),
//               subtitle: Text("${user.gender} • $age years"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class UserCard extends StatelessWidget {
  final User user;

  UserCard(this.user);

  int calculateAge(String dob) {
    final birthDate = DateTime.parse(dob);
    final today = DateTime.now();

    int age = today.year - birthDate.year;

    if (today.month < birthDate.month ||
        (today.month == birthDate.month &&
            today.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  Widget _infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.creamDeep,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photos = user.photos;
    final age = calculateAge(user.dob);
    print(
      "${user.fullname} -> isVerified = ${user.isVerified}",
    );
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserDetailsScreen(userId: user.id),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.14),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// MAIN PHOTO + NAME OVERLAY
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(26),
              ),
              child: SizedBox(
                height: 340,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    photos.isNotEmpty
                        ? Image.network(
                            "$BASE_URL${photos.first.photoUrl}",
                            fit: BoxFit.cover,
                          )
                        : Image.asset(
                            "assets/default_user.png",
                            fit: BoxFit.cover,
                          ),
                    // dark burgundy fade for readable text
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(18, 40, 18, 16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              AppColors.primaryDark.withOpacity(0.92),
                            ],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "${user.fullname}, $age",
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
                    // online badge
                    Positioned(
                      top: 14,
                      right: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.45),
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
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  /// GENDER + COUNTRY CHIPS
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _infoChip(Icons.person_outline, user.gender),
                      _infoChip(Icons.location_on_rounded,
                          user.country ?? "India"),
                    ],
                  ),
                  SizedBox(height: 14),

                  /// SMALL PHOTOS
                  if (photos.length > 1)
                    SizedBox(
                      height: 90,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: photos.length > 4
                            ? 4
                            : photos.length - 1,
                        itemBuilder: (context, index) {

                          final photo = photos[index + 1];

                          /// LAST BOX WITH +COUNT
                          if (index == 3 && photos.length > 4) {
                            return Container(
                              width: 90,
                              margin: EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.black87,
                              ),
                              child: Center(
                                child: Text(
                                  "+${photos.length - 4}",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }

                          return Container(
                            width: 90,
                            margin: EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                "$BASE_URL${photo.photoUrl}",
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}