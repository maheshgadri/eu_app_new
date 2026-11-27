import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _visitLogged = false;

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

  // ✅ SAFELY TRIGGER THE VISIT LOGGING VIA POST-FRAME CALL ONCE ID IS AVAILABLE
  Future<void> addProfileVisit(int viewedUserId) async {
    if (_visitLogged) return;
    _visitLogged = true;

    print("addProfileVisit called for user ID >> $viewedUserId");
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentUserId = prefs.getInt("userId") ?? 0;

      // DON'T SAVE OWN PROFILE VISIT
      if (viewedUserId == currentUserId) {
        print("🚫 Blocked: Tapped on own profile, API will not be called.");
        return;
      }

      await ApiService().post(
        "/api/profile-visits/add",
        data: {
          "profile_user_id": viewedUserId,
          "visitor_id": currentUserId,
        },
      );
      print("✅ PROFILE VISIT SAVED");
    } catch (e) {
      print("❌ PROFILE VISIT ERROR: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final int userId = ModalRoute.of(context)!.settings.arguments as int;

    // Trigger profile visit check right during build assembly frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      addProfileVisit(userId);
    });

    return FutureBuilder(
      future: ApiService().get('/api/users/$userId'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: const Text("Profile")),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text("Profile")),
            body: const Center(child: Text("Failed to load profile")),
          );
        }

        final userJson = Map<String, dynamic>.from(snapshot.data!.data);
        final user = User.fromJson(userJson);

        if (user.photos.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacementNamed(context, '/upload');
          });
        }

        return Scaffold(
          backgroundColor: const Color(0xFFFAF3E7),
          appBar: AppBar(
            title: const Text("Profile"),
            centerTitle: true,
            // actions: [
            //   IconButton(
            //     icon: const Icon(Icons.edit),
            //     onPressed: () {
            //       Navigator.pushNamed(
            //         context,
            //         '/edit-profile',
            //         arguments: user,
            //       );
            //     },
            //   ),
            //   ElevatedButton(
            //     onPressed: () {
            //       Navigator.pushNamed(
            //         context,
            //         '/selfie-verification',
            //         arguments: userId,
            //       );
            //     },
            //     child: const Text("Verify Profile"),
            //   )
            // ],

            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/edit-profile',
                    arguments: user,
                  );
                },
              ),

              if (!user.isVerified)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/selfie-verification',
                        arguments: userId,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      // override the theme's full-width minimum size
                      minimumSize: const Size(0, 38),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      textStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    child: const Text("Verify Profile"),
                  ),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                "Photos",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              user.photos.isEmpty
                  ? const Center(child: Text("No photos uploaded"))
                  : GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: user.photos.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  final photo = user.photos[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      "$BASE_URL${photo.photoUrl}",
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              // DETAILS SECTIONS
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //     "Name: ${user.fullname}",
                      //     style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)
                      // ),

                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Name: ${user.fullname}",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          if (user.isVerified)
                            const Icon(
                              Icons.verified,
                              color: Color(0xFF800020),
                              size: 22,
                            ),
                        ],
                      ),
                      const Divider(height: 20),

                      // ✅ SWAPPED OUT EMAIL FOR COUNTRY
                      Text(
                          "Country: ${user.country ?? 'India'}",
                          style: const TextStyle(fontSize: 16)
                      ),
                      const Divider(height: 20),

                      Text(
                          "Age: ${calculateAge(user.dob)} Yrs",
                          style: const TextStyle(fontSize: 16)
                      ),
                      const Divider(height: 20),

                      // ✅ ADDED HEIGHT
                      Text(
                          "Height: ${user.height != null ? '${user.height} cm' : 'Not specified'}",
                          style: const TextStyle(fontSize: 16)
                      ),
                      const Divider(height: 20),

                      // ✅ ADDED WEIGHT
                      Text(
                          "Weight: ${user.weight != null ? '${user.weight} kg' : 'Not specified'}",
                          style: const TextStyle(fontSize: 16)
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
// class ProfileScreen extends StatefulWidget {
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   int calculateAge(String dob) {
//     final birthDate = DateTime.parse(dob);
//     final today = DateTime.now();
//     int? currentUserId;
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
//
//   @override
//   void initState() {
//     super.initState();
//
//     addProfileVisit();
//   }
//   Future<void> addProfileVisit() async {
//      print("addProfileVisit called>>");
//     try {
//
//       final viewedUserId =
//       ModalRoute.of(context)!.settings.arguments as int;
//
//       final prefs =
//       await SharedPreferences.getInstance();
//
//       final currentUserId =
//           prefs.getInt("userId") ?? 0;
//       print("🚫 Blocked: Tapped on own profile, API will not be called.");
//       // ✅ DON'T SAVE OWN PROFILE VISIT
//       if (viewedUserId == currentUserId) {
//         print("🚫 Blocked: Tapped on own profile, API will not be called.");
//         return;
//       }
//
//       await ApiService().post(
//         "/api/profile-visits/add",
//
//         data: {
//           "profile_user_id": viewedUserId,
//           "visitor_id": currentUserId,
//         },
//       );
//
//       print("✅ PROFILE VISIT SAVED");
//
//     } catch (e) {
//
//       print("❌ PROFILE VISIT ERROR: $e");
//     }
//   }
//   @override
//   Widget build(BuildContext context) {
//     final int userId = ModalRoute.of(context)!.settings.arguments as int;
//
//     return FutureBuilder(
//       future: ApiService().get('/api/users/$userId'),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Scaffold(
//             appBar: AppBar(title: Text("Profile")),
//             body: Center(child: CircularProgressIndicator()),
//           );
//         }
//
//         if (snapshot.hasError) {
//           return Scaffold(
//             appBar: AppBar(title: Text("Profile")),
//             body: Center(child: Text("Failed to load profile")),
//           );
//         }
//
//         // ✅ Access the data property of Response
//         final userJson = Map<String, dynamic>.from(snapshot.data!.data);
//         final user = User.fromJson(userJson);
//         if (user.photos.isEmpty) {
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             Navigator.pushReplacementNamed(context, '/upload');
//           });
//         }
//
//         return Scaffold(
//           appBar: AppBar(
//             title: Text("Profile"),
//             actions: [
//               IconButton(
//                 icon: Icon(Icons.edit),
//                 onPressed: () {
//                   Navigator.pushNamed(
//                     context,
//                     '/edit-profile',
//                     arguments: user,  // pass user object
//                   );
//                 },
//               ),
//
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.pushNamed(
//                     context,
//                     '/selfie-verification',
//                     arguments: userId,
//                   );
//                 },
//                 child: Text("Verify Profile"),
//               )
//             ],
//           ),
//           body: ListView(
//             padding: EdgeInsets.all(16),
//             children: [
//               // CircleAvatar(
//               //   radius: 50,
//               //   backgroundImage: user.photos.isNotEmpty
//               //       ? NetworkImage("https://bdc4-114-143-109-126.ngrok-free.app${user.photos.first.photoUrl}")
//               //       : AssetImage("assets/default_user.png") as ImageProvider,
//               // ),
//
//               SizedBox(height: 20),
//
//               Text(
//                 "Photos",
//                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//               ),
//
//               SizedBox(height: 10),
//
//               user.photos.isEmpty
//                   ? Center(child: Text("No photos uploaded"))
//                   : GridView.builder(
//                 shrinkWrap: true,
//                 physics: NeverScrollableScrollPhysics(),
//                 itemCount: user.photos.length,
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 3, // 3 images per row
//                   crossAxisSpacing: 8,
//                   mainAxisSpacing: 8,
//                 ),
//                 itemBuilder: (context, index) {
//                   final photo = user.photos[index];
//
//                   return ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: Image.network(
//                       "$BASE_URL${photo.photoUrl}",
//                       fit: BoxFit.cover,
//                     ),
//                   );
//                 },
//               ),
//               SizedBox(height: 20),
//               Text("Name: ${user.fullname}", style: TextStyle(fontSize: 18)),
//               SizedBox(height: 10),
//               Text("Email: ${user.email}", style: TextStyle(fontSize: 18)),
//               SizedBox(height: 10),
//               Text("Age: ${calculateAge(user.dob)}"),
//             ],
//           ),
//         );
//       },
//     );
//   }
// }
