

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/user_details/user_details_bloc.dart';
import '../../blocs/user_details/user_details_event.dart';
import '../../blocs/user_details/user_details_state.dart';
import '../../common/constants.dart';
import '../../repositories/user_repository.dart';
import '../../services/api_service.dart';
import '../widgets/photo_carousel.dart';
import 'chat_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// class UserDetailsScreen extends StatelessWidget {
//   final int userId;
//   const UserDetailsScreen({required this.userId});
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
//     return BlocProvider(
//       create: (_) => UserDetailsBloc(UserRepository())..add(LoadUserDetails(userId)),
//       child: Scaffold(
//         appBar: AppBar(title: Text("User Details")),
//         body: BlocBuilder<UserDetailsBloc, UserDetailsState>(
//           builder: (context, state) {
//             if (state is UserDetailsLoading) {
//               return Center(child: CircularProgressIndicator());
//             }
//
//             if (state is UserDetailsLoaded) {
//               final user = state.user;
//               final photos = user.photos.map((p) => p.photoUrl).toList();
//               final age = calculateAge(user.dob);
//
//               return SingleChildScrollView(
//                 child: Column(
//                   children: [
//                     PhotoCarousel(photos: photos),
//                     Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(user.fullname, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//                           SizedBox(height: 6),
//                           Text("${user.gender} • $age years"),
//                           SizedBox(height: 12),
//
//
//
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             return Center(child: Text("Something went wrong"));
//           },
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../common/constants.dart';
import '../../services/api_service.dart';
import 'chat_screen.dart'; // Verify this matches your file path

class UserDetailsScreen extends StatefulWidget {
  final int userId;
  const UserDetailsScreen({required this.userId});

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
    print("addProfileVisit called>>");
    try {
      final viewedUserId = widget.userId;
      final prefs = await SharedPreferences.getInstance();
      final currentUserId = prefs.getInt("userId") ?? 0;

      if (viewedUserId == currentUserId) {
        return;
      }

      await ApiService().post(
        "/api/profile-visits/add",
        data: {
          "profile_user_id": viewedUserId,
          "visitor_id": currentUserId,
        },
      );
      print("Base API Profile Visit Synced Successfully 👍");
    } catch (e) {
      print("❌ PROFILE VISIT ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => UserDetailsBloc(UserRepository())..add(LoadUserDetails(widget.userId)),
      child: BlocBuilder<UserDetailsBloc, UserDetailsState>(
        builder: (context, state) {
          // 1. Handling Loading State Layout
          if (state is UserDetailsLoading) {
            return Scaffold(
              backgroundColor: const Color(0xFFFAF3E7),
              appBar: AppBar(
                title: const Text("Loading..."),
                centerTitle: true,
                elevation: 0,
              ),
              body: const Center(child: CircularProgressIndicator()),
            );
          }

          // 2. Handling Loaded State Layout (Name displays dynamically here)
          if (state is UserDetailsLoaded) {
            final user = state.user;
            final photos = user.photos.map((p) => "$BASE_URL${p.photoUrl}").toList();
            final age = calculateAge(user.dob);

            return Scaffold(
              backgroundColor: const Color(0xFFFAF3E7),
              appBar: AppBar(
                title: Text(user.fullname), // ✅ Dynamic user name title assignment
                centerTitle: true,
                elevation: 0,
              ),
              body: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhotoCarousel(photos: photos),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ---------- Name Header ----------
                          Text(
                            user.fullname,
                            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),

                          // ---------- Core Profile Pills Breakdown ----------
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildProfileChip(Icons.person, "${user.gender} • $age Yrs"),
                              _buildProfileChip(Icons.location_on, user.country ?? "India", iconColor: const Color(0xFF800020)),
                              if (user.lookingFor != null && user.lookingFor!.isNotEmpty)
                                _buildProfileChip(Icons.search, "Looking for: ${user.lookingFor}"),
                              if (user.maritalStatus != null && user.maritalStatus!.isNotEmpty)
                                _buildProfileChip(Icons.favorite_border, user.maritalStatus!),
                            ],
                          ),
                          const SizedBox(height: 20),

                          // ---------- ABOUT ----------
                          if (user.about != null && user.about!.trim().isNotEmpty) ...[
                            const Text("About", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(user.about!, style: const TextStyle(fontSize: 16, color: Colors.black87)),
                            const SizedBox(height: 16),
                          ],

                          // ---------- JOB TITLE ----------
                          if (user.jobTitle?.trim().isNotEmpty == true) ...[
                            const Text("Job Title", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(user.jobTitle!, style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 16),
                          ],

                          // ---------- EDUCATION ----------
                          if (user.education?.trim().isNotEmpty == true) ...[
                            const Text("Education", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(user.education!, style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 16),
                          ],

                          // ---------- HOBBIES ----------
                          if (user.hobbies?.trim().isNotEmpty == true) ...[
                            const Text("Hobbies", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(user.hobbies!, style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 16),
                          ],

                          // ---------- INTERESTS ----------
                          if (user.interests?.trim().isNotEmpty == true) ...[
                            const Text("Interests", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(user.interests!, style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 16),
                          ],

                          // ---------- HEIGHT & WEIGHT ----------
                          if (user.height != null || user.weight != null) ...[
                            const Text("Body Details", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(
                              "Height: ${user.height ?? '-'} cm\nWeight: ${user.weight ?? '-'} kg",
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // ---------- LIFESTYLE ----------
                          if (user.smoking != null || user.drinking != null) ...[
                            const Text("Lifestyle", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(
                              "Smoking: ${user.smoking ?? '-'}\nDrinking: ${user.drinking ?? '-'}",
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // ---------- RELATIONSHIP GOAL ----------
                          if (user.relationshipGoal?.trim().isNotEmpty == true) ...[
                            const Text("Relationship Goal", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Text(user.relationshipGoal!, style: const TextStyle(fontSize: 16)),
                            const SizedBox(height: 24),
                          ],

                          // ========== ⭐ CHAT BUTTON AT THE END ==========
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF800020),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 2,
                              ),
                              icon: const Icon(Icons.chat, color: Colors.white),
                              label: const Text(
                                  "Start Conversation",
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                              ),
                              onPressed: () async {
                                print("CHAT BUTTON CLICKED");
                                final prefs = await SharedPreferences.getInstance();
                                final currentUserId = prefs.getInt('userId');

                                if (currentUserId != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChatScreen(
                                        currentUserId: currentUserId,
                                        receiverId: user.id,
                                        receiverName: user.fullname,
                                      ),
                                    ),
                                  );
                                } else {
                                  print("User session token not verified");
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          // 3. Handling Fallback State Layout
          return Scaffold(
            appBar: AppBar(title: const Text("Error")),
            body: const Center(child: Text("Something went wrong")),
          );
        },
      ),
    );
  }

  Widget _buildProfileChip(IconData icon, String label, {Color iconColor = Colors.black54}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black87),
          ),
        ],
      ),
    );
  }

}

//28/5/2026

// class UserDetailsScreen extends StatefulWidget {
//   final int userId;
//   const UserDetailsScreen({required this.userId});
//
//   @override
//   State<UserDetailsScreen> createState() => _UserDetailsScreenState();
// }
//
// class _UserDetailsScreenState extends State<UserDetailsScreen> {
//   int calculateAge(String dob) {
//     final birthDate = DateTime.parse(dob);
//     final today = DateTime.now();
//     int age = today.year - birthDate.year;
//     PageController controller = PageController();
//
//     if (today.month < birthDate.month ||
//         (today.month == birthDate.month && today.day < birthDate.day)) {
//       age--;
//     }
//     return age;
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     addProfileVisit();
//   }
//   Future<void> addProfileVisit() async {
//     print("addProfileVisit called>>");
//     try {
//       // ✅ FIX: Use the widget parameter directly instead of ModalRoute lookups!
//       final viewedUserId = widget.userId;
//
//       final prefs = await SharedPreferences.getInstance();
//       final currentUserId = prefs.getInt("userId") ?? 0;
//
//       print("Comparing visitor details -> viewedUserId: $viewedUserId, currentUserId: $currentUserId");
//
//       // ✅ DON'T SAVE OWN PROFILE VISIT
//       if (viewedUserId == currentUserId) {
//         print("🚫 Blocked: Tapped on own profile, API will not be called.");
//         return;
//       }
//
//       await ApiService().post(
//         "/api/profile-visits/add",
//         data: {
//           "profile_user_id": viewedUserId,
//           "visitor_id": currentUserId,
//         },
//       );
//
//       print("✅ PROFILE VISIT SAVED SUCCESSFULLY");
//
//     } catch (e) {
//       print("❌ PROFILE VISIT ERROR: $e");
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//
//
//
//     return BlocProvider(
//       create: (_) =>
//       UserDetailsBloc(UserRepository())..add(LoadUserDetails(widget.userId)),
//       child: Scaffold(
//         appBar: AppBar(title: const Text("User Details")),
//         body: BlocBuilder<UserDetailsBloc, UserDetailsState>(
//           builder: (context, state) {
//             if (state is UserDetailsLoading) {
//               return const Center(child: CircularProgressIndicator());
//             }
//
//             if (state is UserDetailsLoaded) {
//               final user = state.user;
//               // final photos =
//               // user.photos.map((p) => p.photoUrl).toList();
//               final photos = user.photos
//                   .map((p) => "$BASE_URL${p.photoUrl}")
//                   .toList();
//               final age = calculateAge(user.dob);
//
//               return SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     PhotoCarousel(photos: photos),
//
//                     // ---------- Basic Info ----------
//                     Padding(
//                       padding: const EdgeInsets.all(16.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(user.fullname,
//                               style: const TextStyle(
//                                   fontSize: 26,
//                                   fontWeight: FontWeight.bold)),
//                           const SizedBox(height: 6),
//                           Text("${user.gender} • $age years",
//                               style:
//                               const TextStyle(color: Colors.grey)),
//                           const SizedBox(height: 20),
//
//                           // ---------- ABOUT ----------
//                           if (user.about != null && user.about!.trim().isNotEmpty) ...[
//                             const Text(
//                               "About",
//                               style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                             ),
//                             const SizedBox(height: 6),
//
//                             Text(
//                               user.about ?? "",
//                               style: const TextStyle(fontSize: 16),
//                             ),
//
//                             const SizedBox(height: 16),
//                           ],
//
// // ---------- ACTION BUTTONS (CHAT + LIKE) ----------
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                             children: [
//
//                               // ⭐ CHAT BUTTON
//                               ElevatedButton.icon(
//                                 style: ElevatedButton.styleFrom(
//                                   backgroundColor: Color(0xFF800020),
//                                   padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                                 ),
//                                 icon: Icon(Icons.chat, color: Colors.white),
//                                 label: Text("Chat", style: TextStyle(color: Colors.white, fontSize: 16)),
//                                 // onPressed: () {
//                                 //   print("CHAT BUTTON CLICKED");
//                                 //
//                                 //   final authState = context.read<AuthBloc>().state;
//                                 //
//                                 //   if (authState is AuthSuccess) {
//                                 //     print("AUTH SUCCESS: ${authState.data}");
//                                 //
//                                 //     final currentUserId = authState.data["userId"];
//                                 //     print("Logged in user ID: $currentUserId");
//                                 //
//                                 //     Navigator.push(
//                                 //       context,
//                                 //       MaterialPageRoute(
//                                 //         builder: (_) => ChatScreen(
//                                 //           currentUserId: currentUserId,
//                                 //           receiverId: user.id,
//                                 //           receiverName: user.fullname,
//                                 //         ),
//                                 //       ),
//                                 //     );
//                                 //   } else {
//                                 //     print("User not logged in");
//                                 //   }
//                                 // },
//                                   onPressed: () async {
//                                     print("CHAT BUTTON CLICKED");
//
//                                     final prefs = await SharedPreferences.getInstance();
//                                     final currentUserId = prefs.getInt('userId');
//
//                                     if (currentUserId != null) {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (_) => ChatScreen(
//                                             currentUserId: currentUserId,
//                                             receiverId: user.id,
//                                             receiverName: user.fullname,
//                                           ),
//                                         ),
//                                       );
//                                     } else {
//                                       print("User not logged in");
//                                     }
//                                   }
//                               )
//                               ,
//
//                               // ⭐ LIKE BUTTON
//                               // ElevatedButton.icon(
//                               //   style: ElevatedButton.styleFrom(
//                               //     backgroundColor: Colors.pink,
//                               //     padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                               //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
//                               //   ),
//                               //   icon: const Icon(Icons.favorite, color: Colors.white),
//                               //   label: const Text("Like", style: TextStyle(color: Colors.white, fontSize: 16)),
//                               //   onPressed: () {
//                               //     // TODO: Call like API
//                               //     print("Liked user: ${user.id}");
//                               //   },
//                               // ),
//                             ],
//                           ),
//
//                           const SizedBox(height: 24),
//
// // ---------- JOB TITLE ----------
//             if (user.jobTitle?.trim().isNotEmpty == true) ...[
//             const Text("Job Title",
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(user.jobTitle ?? "", style: const TextStyle(fontSize: 16)),
//             const SizedBox(height: 16),
//             ],
//
// // ---------- EDUCATION ----------
//             if (user.education?.trim().isNotEmpty == true) ...[
//             const Text("Education",
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(user.education ?? "", style: const TextStyle(fontSize: 16)),
//             const SizedBox(height: 16),
//             ],
//
// // ---------- HOBBIES ----------
//             if (user.hobbies?.trim().isNotEmpty == true) ...[
//             const Text("Hobbies",
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(user.hobbies ?? "", style: const TextStyle(fontSize: 16)),
//             const SizedBox(height: 16),
//             ],
//
// // ---------- INTERESTS ----------
//             if (user.interests?.trim().isNotEmpty == true) ...[
//             const Text("Interests",
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(user.interests ?? "", style: const TextStyle(fontSize: 16)),
//             const SizedBox(height: 16),
//             ],
//
// // ---------- HEIGHT & WEIGHT ----------
//             if (user.height != null || user.weight != null) ...[
//             const Text("Details",
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(
//             "Height: ${user.height ?? '-'} cm\n"
//             "Weight: ${user.weight ?? '-'} kg",
//             style: const TextStyle(fontSize: 16),
//             ),
//             const SizedBox(height: 16),
//             ],
//
// // ---------- LIFESTYLE ----------
//             if (user.smoking != null || user.drinking != null) ...[
//             const Text("Lifestyle",
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(
//             "Smoking: ${user.smoking ?? '-'}\n"
//             "Drinking: ${user.drinking ?? '-'}",
//             style: const TextStyle(fontSize: 16),
//             ),
//             const SizedBox(height: 16),
//             ],
//
// // ---------- RELATIONSHIP GOAL ----------
//             if (user.relationshipGoal?.trim().isNotEmpty == true) ...[
//             const Text("Relationship Goal",
//             style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             const SizedBox(height: 6),
//             Text(user.relationshipGoal ?? "", style: const TextStyle(fontSize: 16)),
//             ],
//
//                       ]),
//                     ),
//                   ],
//                 ),
//               );
//             }
//
//             return const Center(child: Text("Something went wrong"));
//           },
//         ),
//       ),
//     );
//   }
// }
