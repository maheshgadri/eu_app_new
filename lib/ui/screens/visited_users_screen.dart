import 'package:eufl/ui/screens/user_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/constants.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';


import 'package:flutter/material.dart';
import '../../common/constants.dart';
import '../../services/api_service.dart';

import 'package:flutter/material.dart';
import '../../common/constants.dart';
import '../../services/api_service.dart';
import 'user_details_screen.dart'; // ✅ Imported your user details screen component file

import 'package:flutter/material.dart';
import '../../common/constants.dart';
import '../../models/user.dart'; // ✅ Imports your structured User model class
import '../../services/api_service.dart';
import 'user_details_screen.dart'; // ✅ Imports your updated UserDetailsScreen component

class VisitedUsersScreen extends StatefulWidget {
  final int userId;
  const VisitedUsersScreen({
    super.key,
    required this.userId,
  });

  @override
  State<VisitedUsersScreen> createState() => _VisitedUsersScreenState();
}

class _VisitedUsersScreenState extends State<VisitedUsersScreen> {
  List dynamicVisits = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadVisits();
  }

  Future<void> loadVisits() async {
    try {
      final res = await ApiService().get(
        "/api/profile-visits/${widget.userId}",
      );
      setState(() {
        dynamicVisits = res.data ?? [];
        loading = false;
      });
    } catch (e) {
      print("Error fetching profile visitors: $e");
      setState(() {
        loading = false;
      });
    }
  }

  // Helper method to calculate age dynamically from the parsed User object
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

  // Helper to format timestamps cleanly into "time ago" relative strings
  String timeAgo(String? dateStr) {
    if (dateStr == null) return "Just now";
    try {
      final visitTime = DateTime.parse(dateStr).toLocal();
      final diff = DateTime.now().difference(visitTime);
      if (diff.inMinutes < 1) {
        return "Just now";
      }
      if (diff.inMinutes < 60) {
        return "${diff.inMinutes} min ago";
      }
      if (diff.inHours < 24) {
        return "${diff.inHours} hr ago";
      }
      return "${diff.inDays} days ago";
    } catch (e) {
      return "Sometime ago";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3E7),
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          "Visited My Page",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF800020),
          ),
        ),
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(color: Color(0xFF800020)),
      )
          : dynamicVisits.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text(
              "No visitors yet",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        itemCount: dynamicVisits.length,
        itemBuilder: (context, index) {
          final item = dynamicVisits[index];

          // ✅ 1. Check if visitor map data exists
          if (item["visitor"] == null) return const SizedBox.shrink();

          // ✅ 2. Pass the nested map data strictly into your User class parser!
          final User visitor = User.fromJson(Map<String, dynamic>.from(item["visitor"]));

          // ✅ 3. Safely grab the first photo out of your instantiated model object
          String? photoUrl = visitor.photos.isNotEmpty ? visitor.photos.first.photoUrl : null;

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFF1E4CF), width: 2),
                ),
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
                      ? NetworkImage("$BASE_URL$photoUrl")
                      : const AssetImage("assets/default_user.png") as ImageProvider,
                ),
              ),
              title: Text(
                visitor.fullname.isNotEmpty ? visitor.fullname : "Anonymous User",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.cake, size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        // ✅ 4. Read data cleanly from the object properties
                        Text(
                          "${calculateAge(visitor.dob)} yrs",
                          style: TextStyle(color: Colors.grey[800], fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.location_on, size: 14, color: const Color(0xFF800020)),
                        const SizedBox(width: 4),
                        // ✅ Reads country value handled by your model factory defaults
                        Text(
                          visitor.country ?? "India",
                          style: TextStyle(color: Colors.grey[800], fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      timeAgo(item["createdAt"]),
                      style: const TextStyle(
                        color: Color(0xFF800020),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              trailing: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: Colors.grey[400],
              ),
              onTap: () {
                // ✅ Push to your newly structured UserDetailsScreen with the strict integer ID
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserDetailsScreen(
                      userId: visitor.id,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

// class VisitedUsersScreen extends StatefulWidget {
//   final int userId;
//   const VisitedUsersScreen({
//     super.key,
//     required this.userId,
//   });
//
//   @override
//   State<VisitedUsersScreen> createState() => _VisitedUsersScreenState();
// }
//
// class _VisitedUsersScreenState extends State<VisitedUsersScreen> {
//   List dynamicVisits = [];
//   bool loading = true;
//
//   @override
//   void initState() {
//     super.initState();
//     loadVisits();
//   }
//
//   Future<void> loadVisits() async {
//     try {
//       // Points directly to: app.use("/api/profile-visits", profileVisitRoutes);
//       final res = await ApiService().get(
//         "/api/profile-visits/${widget.userId}",
//       );
//       setState(() {
//         dynamicVisits = res.data ?? [];
//         loading = false;
//       });
//     } catch (e) {
//       print("Error fetching profile visitors: $e");
//       setState(() {
//         loading = false;
//       });
//     }
//   }
//
//   String timeAgo(String? dateStr) {
//     if (dateStr == null) return "Just now";
//     try {
//       final visitTime = DateTime.parse(dateStr).toLocal();
//       final diff = DateTime.now().difference(visitTime);
//       if (diff.inMinutes < 1) {
//         return "Just now";
//       }
//       if (diff.inMinutes < 60) {
//         return "${diff.inMinutes} min ago";
//       }
//       if (diff.inHours < 24) {
//         return "${diff.inHours} hr ago";
//       }
//       return "${diff.inDays} days ago";
//     } catch (e) {
//       return "Sometime ago";
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFFAF3E7),
//       appBar: AppBar(
//         elevation: 0,
//         centerTitle: true,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//         title: const Text(
//           "Visited My Page",
//           style: TextStyle(
//             fontSize: 22,
//             fontWeight: FontWeight.bold,
//             color: Color(0xFF800020),
//           ),
//         ),
//       ),
//       body: loading
//           ? const Center(
//         child: CircularProgressIndicator(color: Color(0xFF800020)),
//       )
//           : dynamicVisits.isEmpty
//           ? Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
//             const SizedBox(height: 12),
//             Text(
//               "No visitors yet",
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//                 color: Colors.grey[600],
//               ),
//             ),
//           ],
//         ),
//       )
//           : ListView.builder(
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
//         itemCount: dynamicVisits.length,
//         itemBuilder: (context, index) {
//           final item = dynamicVisits[index];
//           final visitor = item["visitor"];
//
//           if (visitor == null) return const SizedBox.shrink();
//
//           // Safely extract the profile image URL
//           String? photoUrl;
//           if (visitor["photos"] != null && (visitor["photos"] as List).isNotEmpty) {
//             photoUrl = visitor["photos"][0]["photo_url"];
//           }
//
//           return Container(
//             margin: const EdgeInsets.symmetric(vertical: 6),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(14),
//               boxShadow: const [
//                 BoxShadow(
//                   color: Colors.black12,
//                   blurRadius: 6,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: ListTile(
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               leading: Container(
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   border: Border.all(color: const Color(0xFFF1E4CF), width: 2),
//                 ),
//                 child: CircleAvatar(
//                   radius: 28,
//                   backgroundColor: Colors.grey[200],
//                   backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
//                       ? NetworkImage("$BASE_URL$photoUrl")
//                       : const AssetImage("assets/default_user.png") as ImageProvider,
//                 ),
//               ),
//               title: Text(
//                 visitor["fullname"] ?? "Anonymous User",
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//               ),
//               subtitle: Padding(
//                 padding: const EdgeInsets.only(top: 4.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Icon(Icons.cake, size: 14, color: Colors.grey[600]),
//                         const SizedBox(width: 4),
//                         Text(
//                           "${visitor["age"] ?? "N/A"} yrs",
//                           style: TextStyle(color: Colors.grey[800], fontSize: 13),
//                         ),
//                         const SizedBox(width: 12),
//                         Icon(Icons.location_on, size: 14, color: Colors.grey[600]),
//                         const SizedBox(width: 4),
//                         Text(
//                           visitor["country"] ?? "India",
//                           style: TextStyle(color: Colors.grey[800], fontSize: 13),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       timeAgo(item["visited_at"]),
//                       style: const TextStyle(
//                         color: Color(0xFF800020),
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               trailing: Icon(
//                 Icons.arrow_forward_ios,
//                 size: 14,
//                 color: Colors.grey[400],
//               ),
//               onTap: () {
//                 // ✅ Directly instantiate and push UserDetailsScreen
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (_) => UserDetailsScreen(
//                       userId: visitor["id"],
//                     ),
//                   ),
//                 );
//               },
//             ),
//           );
//         },
//       ),
//     );
//   }
// }