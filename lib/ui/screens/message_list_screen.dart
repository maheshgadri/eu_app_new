import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user.dart';
import '../../models/user_photo.dart';
import '../../services/api_service.dart';
import 'chat_screen.dart';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user.dart';
import '../../services/api_service.dart';
import '../../common/constants.dart';
import 'chat_screen.dart';


class MessagesListScreen extends StatefulWidget {
  @override
  _MessagesListScreenState createState() => _MessagesListScreenState();
}

class _MessagesListScreenState extends State<MessagesListScreen> {
  int userId = 0;
  Future<List<Map<String, dynamic>>>? _messagesFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    loadUserAndFetchChats();
  }

  Future<void> loadUserAndFetchChats() async {
    final arg = ModalRoute.of(context)?.settings.arguments;

    if (arg != null && arg is int) {
      userId = arg;
    } else {
      final prefs = await SharedPreferences.getInstance();
      userId = prefs.getInt('userId') ?? 0;
    }

    print("🔥 USER ID: $userId");

    setState(() {
      _messagesFuture = fetchChats();
    });
  }

  Future<List<Map<String, dynamic>>> fetchChats() async {
    try {
      final res = await ApiService().get("/api/inbox/$userId");

      print("📦 API RESPONSE: ${res.data}");

      if (res.data == null) return [];

      return List<Map<String, dynamic>>.from(res.data);
    } catch (e) {
      print("❌ FETCH ERROR: $e");
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Messages")),

      body: _messagesFuture == null
          ? Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Map<String, dynamic>>>(
        future: _messagesFuture,
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            print("❌ SNAPSHOT ERROR: ${snapshot.error}");
            return Center(child: Text("Failed to load messages"));
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Center(child: Text("No data available"));
          }

          final chats = snapshot.data!;

          if (chats.isEmpty) {
            return Center(child: Text("No messages yet"));
          }

          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (_, i) {
              final chat = chats[i];

              print("🧪 CHAT ITEM: $chat");

              // ✅ SAFE USER EXTRACTION
              final userMap = chat['user'] ?? {};

              // ✅ SAFE USER PARSE
              // User userObj;
              // try {
              //   userObj = User.fromJson(userMap);
              // } catch (e) {
              //   print("❌ USER PARSE ERROR: $e");
              //   return SizedBox(); // skip broken item
              // }

              // final userObj = User(
              //   id: userMap['id'] ?? 0,
              //   fullname: userMap['fullname'] ?? "",
              //   email: userMap['email'] ?? "",
              //   gender: userMap['gender'] ?? "",
              //   dob: userMap['dob'] ?? "",
              //   photos: (userMap['photos'] as List? ?? [])
              //       .map((p) => UserPhoto.fromJson(p))
              //       .toList(),
              // );

              final userObj = User(
                id: userMap['id'] ?? 0,
                fullname: userMap['fullname'] ?? "",
                email: userMap['email'] ?? "",
                gender: userMap['gender'] ?? "",
                dob: userMap['dob'] ?? "",

                isVerified: userMap['is_verified'] == true ||
                    userMap['is_verified'] == 1,
                // ✅ ADD THESE
                isOnline: userMap['is_online'] == true ||
                    userMap['is_online'] == 1,

                lastSeen: userMap['last_seen'],

                photos: (userMap['photos'] as List? ?? [])
                    .map((p) => UserPhoto.fromJson(p))
                    .toList(),
              );

              final lastMessage = chat['lastMessage'] ?? "";
              final time = chat['time'] ?? "";
              final unreadCount = int.tryParse(
                    chat['unreadCount']?.toString() ?? '0',
                  ) ??
                  0;

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: (userObj.photos.isNotEmpty &&
                      userObj.photos[0].photoUrl.isNotEmpty)
                      ? NetworkImage(
                      "$BASE_URL${userObj.photos[0].photoUrl}")
                      : AssetImage("assets/default_user.png")
                  as ImageProvider,
                ),

                title: Row(
                  children: [
                    Flexible(
                      child: Text(
                        userObj.fullname.isNotEmpty
                            ? userObj.fullname
                            : "Unknown",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: unreadCount > 0
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    // Green dot to the right of the name only while online
                    if (userObj.isOnline) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ],
                ),

                subtitle: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight:
                        unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),

                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(time),
                    if (unreadCount > 0) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF800020),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          unreadCount.toString(),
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
              );
            },
          );
        },
      ),
    );
  }
}

// class MessagesListScreen extends StatefulWidget {
//   @override
//   _MessagesListScreenState createState() => _MessagesListScreenState();
// }
//
// class _MessagesListScreenState extends State<MessagesListScreen> {
//   late int userId;
//   late Future<List<Map<String, dynamic>>> _messagesFuture;
//
//   @override
//   Future<void> didChangeDependencies() async {
//     super.didChangeDependencies();
//     // userId = ModalRoute.of(context)?.settings.arguments as int;
//     final arg = ModalRoute.of(context)?.settings.arguments;
//
//     if (arg != null && arg is int) {
//       userId = arg;
//     } else {
//       final prefs = await SharedPreferences.getInstance();
//       userId = prefs.getInt('userId') ?? 0;
//     }
//     _messagesFuture = fetchChats();
//   }
//
//   Future<List<Map<String, dynamic>>> fetchChats() async {
//     try {
//       final res = await ApiService().get("/api/inbox/$userId");
//
//       // API should return:
//       // [
//       //   { "user": {id, fullname, photo}, "lastMessage": "Hi there", "time": "10:45 AM" },
//       //   ...
//       // ]
//
//       return List<Map<String, dynamic>>.from(res.data);
//     } catch (e) {
//       print("Error fetching chats: $e");
//       throw e;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Messages")),
//
//       body: FutureBuilder(
//         future: _messagesFuture,
//         builder: (ctx, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting)
//             return Center(child: CircularProgressIndicator());
//
//           if (snapshot.hasError)
//             return Center(child: Text("Failed to load messages"));
//
//           final chats = snapshot.data!;
//
//           if (chats.isEmpty) {
//             return Center(child: Text("No messages yet"));
//           }
//
//           return ListView.builder(
//             itemCount: chats.length,
//             itemBuilder: (_, i) {
//               final chat = chats[i];
//               // final user = chat['user'];
//               // final userObj = User.fromJson(user);
//               final user = chat['user'] ?? {};
//               final userObj = User.fromJson(user);
//               print("CHAT DATA: $chat");
//               return ListTile(
//                 leading: CircleAvatar(
//                   backgroundImage: userObj.photos.isNotEmpty
//                       ? NetworkImage("http://localhost:5001${userObj.photos[0].photoUrl}")
//                       : AssetImage("assets/default_user.png") as ImageProvider,
//                 ),
//                 title: Text(userObj.fullname),
//                 subtitle: Text(chat['lastMessage'] ?? ""),
//                 trailing: Text(chat['time'] ?? ""),
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => ChatScreen(
//                         currentUserId: userId,
//                         receiverId: userObj.id,
//                         receiverName: userObj.fullname,
//                       ),
//                     ),
//                   );
//                 },
//               );
//               ;
//             },
//           );
//         },
//       ),
//     );
//   }
// }
