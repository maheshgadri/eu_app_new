import 'package:eufl/common/constants.dart';
import 'package:eufl/ui/screens/visited_users_screen.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/chat/chat_cubit.dart';
import '../../blocs/feed/feed_bloc.dart';
import '../../blocs/feed/feed_event.dart';
import '../../blocs/feed/feed_state.dart';
import '../../services/api_service.dart';
import '../widgets/user_card.dart';
import '../../models/user.dart';

// class FeedScreen extends StatefulWidget {
//   @override State<FeedScreen> createState() => _FeedScreenState();
// }
//
// class _FeedScreenState extends State<FeedScreen> {
//   int userId = 1;
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     userId = ModalRoute.of(context)!.settings.arguments as int? ?? 1;
//     BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
//   }
//
//   @override Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Discover")),
//       body: BlocBuilder<FeedBloc, FeedState>(
//         builder: (ctx, state) {
//           if (state is FeedLoading) return Center(child: CircularProgressIndicator());
//           if (state is FeedLoaded) {
//             final List<User> users = state.users;
//             if (users.isEmpty) return Center(child: Text("No users found"));
//             return ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (_, i) => UserCard(users[i]),
//             );
//           }
//           if (state is FeedFailure) return Center(child: Text("Error: \${state.error}"));
//           return Center(child: Text("No Data"));
//         },
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/user_card.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/user_card.dart';

// class FeedScreen extends StatefulWidget {
//   @override
//   State<FeedScreen> createState() => _FeedScreenState();
// }
//
// class _FeedScreenState extends State<FeedScreen> {
//   int userId = 1;
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // Get userId from previous screen arguments
//     userId = ModalRoute.of(context)!.settings.arguments as int? ?? 1;
//
//     // Load feed for this user
//     BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Discover")),
//       drawer: _buildDrawer(context),
//       body: BlocBuilder<FeedBloc, FeedState>(
//         builder: (ctx, state) {
//           if (state is FeedLoading) return Center(child: CircularProgressIndicator());
//
//           if (state is FeedLoaded) {
//             final users = state.users;
//             if (users.isEmpty) return Center(child: Text("No users found"));
//
//             return ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (_, i) => UserCard(users[i]),
//             );
//           }
//
//           if (state is FeedFailure) return Center(child: Text("Error: ${state.error}"));
//
//           return Center(child: Text("No Data"));
//         },
//       ),
//     );
//   }
//
//   // -------------------------------
//   // Navigation Drawer
//   // -------------------------------
//   Widget _buildDrawer(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           BlocBuilder<FeedBloc, FeedState>(
//             builder: (ctx, state) {
//               if (state is FeedLoaded && state.users.isNotEmpty) {
//                 // Safe way to get logged-in user
//                 final loggedUser = state.users.firstWhere(
//                       (u) => u.id == userId,
//                   orElse: () => state.users[0],
//                 );
//
//                 return UserAccountsDrawerHeader(
//                   currentAccountPicture: CircleAvatar(
//                     backgroundImage: loggedUser.photos.isNotEmpty
//                         ? NetworkImage("http://10.0.2.2:5001${loggedUser.photos.first.photoUrl}")
//                         : AssetImage("assets/default_user.png") as ImageProvider,
//                   ),
//                   accountName: Text(loggedUser.fullname),
//                   accountEmail: Text(loggedUser.email),
//                   onDetailsPressed: () {
//                     Navigator.pop(context);
//                     Navigator.pushNamed(context, '/profile', arguments: loggedUser.id);
//                   },
//                 );
//               }
//
//               return DrawerHeader(
//                 child: Center(child: Text("User")),
//               );
//             },
//           ),
//
//           ListTile(
//             leading: Icon(Icons.person),
//             title: Text("Profile"),
//             onTap: () {
//               Navigator.pop(context);
//               Navigator.pushNamed(context, '/profile', arguments: userId);
//             },
//           ),
//
//           ListTile(
//             leading: Icon(Icons.settings),
//             title: Text("Settings"),
//             onTap: () {
//               // Navigate to settings screen
//             },
//           ),
//
//           Divider(),
//
//           ListTile(
//             leading: Icon(Icons.logout, color: Colors.red),
//             title: Text("Logout", style: TextStyle(color: Colors.red)),
//             onTap: () {
//               Navigator.pushReplacementNamed(context, '/login');
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/user_card.dart';

// class FeedScreen extends StatefulWidget {
//   @override
//   State<FeedScreen> createState() => _FeedScreenState();
// }
//
// class _FeedScreenState extends State<FeedScreen> {
//   int userId = 1;
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // Get logged-in userId from previous screen
//     userId = ModalRoute.of(context)!.settings.arguments as int? ?? 1;
//
//     // Load feed for this user
//     BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Discover")),
//       drawer: _buildDrawer(context),
//       body: BlocBuilder<FeedBloc, FeedState>(
//         builder: (ctx, state) {
//           if (state is FeedLoading) return Center(child: CircularProgressIndicator());
//
//           if (state is FeedLoaded) {
//             final users = state.users;
//             if (users.isEmpty) return Center(child: Text("No users found"));
//
//             return ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (_, i) => UserCard(users[i]),
//             );
//           }
//
//           if (state is FeedFailure) return Center(child: Text("Error: ${state.error}"));
//
//           return Center(child: Text("No Data"));
//         },
//       ),
//     );
//   }
//
//   // -------------------------------
//   // Navigation Drawer
//   // -------------------------------
//   Widget _buildDrawer(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         padding: EdgeInsets.zero,
//         children: [
//           BlocBuilder<FeedBloc, FeedState>(
//             builder: (ctx, state) {
//               if (state is FeedLoaded && state.users.isNotEmpty) {
//                 // Get logged-in user safely
//                 final loggedUser = state.users.firstWhere(
//                       (u) => u.id == userId,
//                   orElse: () => state.users[0],
//                 );
//
//                 return UserAccountsDrawerHeader(
//                   currentAccountPicture: CircleAvatar(
//                     backgroundImage: loggedUser.photos.isNotEmpty
//                         ? NetworkImage(
//                         "https://1f6375aa26e3.ngrok-free.app${loggedUser.photos.first.photoUrl}")
//                         : AssetImage("assets/default_user.png") as ImageProvider,
//                   ),
//                   accountName: Text(loggedUser.fullname),
//                   accountEmail: Text(loggedUser.email),
//                   onDetailsPressed: () {
//                     Navigator.pop(context);
//                     Navigator.pushNamed(context, '/profile', arguments: loggedUser.id);
//                   },
//                 );
//               }
//
//               return DrawerHeader(
//                 decoration: BoxDecoration(color: Color(0xFF800020)),
//                 child: Center(child: Text("User", style: TextStyle(color: Colors.white))),
//               );
//             },
//           ),
//
//           ListTile(
//             leading: Icon(Icons.person),
//             title: Text("Profile"),
//             onTap: () {
//               Navigator.pop(context);
//               Navigator.pushNamed(context, '/profile', arguments: userId);
//             },
//           ),
//
//           ListTile(
//             leading: Icon(Icons.settings),
//             title: Text("Settings"),
//             onTap: () {
//               // Navigate to settings screen
//             },
//           ),
//
//           Divider(),
//
//           ListTile(
//             leading: Icon(Icons.logout, color: Colors.red),
//             title: Text("Logout", style: TextStyle(color: Colors.red)),
//             onTap: () {
//               // Clear session if needed
//               Navigator.pushReplacementNamed(context, '/login');
//             },
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/user_card.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/user_card.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/user_card.dart';



import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


// class FeedScreen extends StatefulWidget {
//   @override
//   State<FeedScreen> createState() => _FeedScreenState();
// }
//
// class _FeedScreenState extends State<FeedScreen> {
//   int userId = 1;
//
//   late Future<User> _loggedInUserFuture;
//
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//
//     // Get userId from arguments
//     userId = ModalRoute.of(context)?.settings.arguments as int? ?? 1;
//
//     print("userid >> $userId");
//
//     // Load feed
//     BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
//
//     // Fetch logged-in user from API using ApiService
//     _loggedInUserFuture = fetchLoggedInUser(userId);
//   }
//
//   Future<User> fetchLoggedInUser(int id) async {
//     try {
//       final res = await ApiService().get('/api/users/$id');
//       // API should return: { id, fullname, email, photos: [{photo_url}, ...] }
//       return User.fromJson(res.data);
//     } catch (e) {
//       print("Error fetching user: $e");
//       throw e;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Discover")),
//       drawer: _buildDrawer(context),
//       body: BlocBuilder<FeedBloc, FeedState>(
//         builder: (ctx, state) {
//           if (state is FeedLoading) return Center(child: CircularProgressIndicator());
//
//           if (state is FeedLoaded) {
//             final users = state.users;
//             if (users.isEmpty) return Center(child: Text("No users found"));
//
//             return ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (_, i) => UserCard(users[i]),
//             );
//           }
//
//           if (state is FeedFailure) return Center(child: Text("Error: ${state.error}"));
//
//           return Center(child: Text("No Data"));
//         },
//       ),
//     );
//   }
//
//   Widget _buildDrawer(BuildContext context) {
//     return Drawer(
//       child: FutureBuilder<User>(
//         future: _loggedInUserFuture,
//         builder: (ctx, snapshot) {
//           if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
//           final loggedUser = snapshot.data!;
//
//           return ListView(
//             padding: EdgeInsets.zero,
//             children: [
//               UserAccountsDrawerHeader(
//                 currentAccountPicture: CircleAvatar(
//                   backgroundImage: loggedUser.photos.isNotEmpty
//                       ? NetworkImage("http://localhost:5001${loggedUser.photos.first.photoUrl}")
//                       : AssetImage("assets/default_user.png") as ImageProvider,
//                 ),
//                 accountName: Text(loggedUser.fullname),
//                 accountEmail: Text(loggedUser.email),
//                 onDetailsPressed: () {
//                   Navigator.pop(context);
//                   Navigator.pushNamed(context, '/profile', arguments: loggedUser.id);
//                 },
//               ),
//
//               ListTile(
//                 leading: Icon(Icons.person),
//                 title: Text("Profile"),
//                 onTap: () {
//                   Navigator.pop(context);
//                   Navigator.pushNamed(context, '/profile', arguments: loggedUser.id);
//                 },
//               ),
//
//               ListTile(
//                 leading: Icon(Icons.settings),
//                 title: Text("Settings"),
//                 onTap: () {
//                   // Navigate to settings screen
//                 },
//               ),
//
//               Divider(),
//
//               ListTile(
//                 leading: Icon(Icons.logout, color: Colors.red),
//                 title: Text("Logout", style: TextStyle(color: Colors.red)),
//                 onTap: () {
//                   Navigator.pushReplacementNamed(context, '/login');
//                 },
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'filter_screen.dart';


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
//



// class FeedScreen extends StatefulWidget {
//   @override
//   State<FeedScreen> createState() => _FeedScreenState();
// }
//
// class _FeedScreenState extends State<FeedScreen> {
//   int userId = 1;
//   late Future<User> _loggedInUserFuture;
//   bool _isLoaded = false;
//
//   @override
//
//   void initState() {
//     super.initState();
//
//     Future.microtask(() {
//       userId = ModalRoute.of(context)?.settings.arguments as int? ?? 1;
//
//       // Load feed only once → filters will not reset
//       BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
//     });
//   }
//
//   @override
//   // void didChangeDependencies() {
//   //   super.didChangeDependencies();
//   //
//   //   // Fetch user for drawer safely
//   //   final arg = ModalRoute.of(context)?.settings.arguments;
//   //   userId = arg is int ? arg : userId;
//   //
//   //   _loggedInUserFuture = fetchLoggedInUser(userId);
//   // }
//
//   @override
//   void didChangeDependencies() async {
//     super.didChangeDependencies();
//
//     if (_isLoaded) return;
//
//     final arg = ModalRoute.of(context)?.settings.arguments;
//
//     if (arg != null && arg is int) {
//       userId = arg; // ✅ from login
//     } else {
//       final prefs = await SharedPreferences.getInstance();
//       userId = prefs.getInt('userId') ?? 1; // ✅ fallback
//     }
//
//     print("🔥 USER ID IN FEED: $userId");
//
//     // ✅ Load feed
//     BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
//
//     // ✅ Load drawer user
//     _loggedInUserFuture = fetchLoggedInUser(userId);
//
//     _isLoaded = true;
//   }
//
//   Future<User> fetchLoggedInUser(int id) async {
//     try {
//       final res = await ApiService().get('/api/users/$id');
//       // API should return: { id, fullname, email, photos: [{photo_url}, ...] }
//       return User.fromJson(res.data);
//     } catch (e) {
//       print("Error fetching logged-in user: $e");
//       throw e;
//     }
//   }
//   Future<void> applyFilters(Map<String, dynamic> filters) async {
//     if (filters['ageRange'] == null || filters['lookingFor'] == null) return;
//
//     final minAge = filters['ageRange'].start.round();
//     final maxAge = filters['ageRange'].end.round();
//     final lookingFor = filters['lookingFor'].toString().toLowerCase();
//
//     try {
//       final res = await ApiService().get(
//         '/api/feed/filter',
//         queryParameters: {
//           'minAge': minAge,
//           'maxAge': maxAge,
//           'lookingFor': lookingFor,
//           'excludeUserId': userId,
//         },
//       );
//
//       final usersData = res.data['users'] as List;
//       final filteredUsers = usersData.map((u) => User.fromJson(u)).toList();
//
//       BlocProvider.of<FeedBloc>(context).add(UpdateFilteredFeed(filteredUsers));
//
//     } catch (e) {
//       print("Error applying filters: $e");
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("Failed to fetch filtered users")));
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Discover"),
//         actions: [
//       IconButton(
//       icon: Icon(Icons.filter_list),
//       onPressed: () async {
//         final filters = await Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => FilterScreen()),
//         );
//
//         if (filters != null) {
//           print("Selected filters: $filters");
//           applyFilters(filters);
//           // TODO: Call your API with filter params
//           // e.g., BlocProvider.of<FeedBloc>(context).add(LoadFeedWithFilters(userId, filters));
//         }
//       },
//     ),
//
//         ],
//       ),
//
//       drawer: _buildDrawer(context),
//       body: BlocBuilder<FeedBloc, FeedState>(
//         builder: (ctx, state) {
//           if (state is FeedLoading) return Center(child: CircularProgressIndicator());
//
//           if (state is FeedLoaded) {
//             final users = state.users;
//             if (users.isEmpty) return Center(child: Text("No users found"));
//
//             return ListView.builder(
//               itemCount: users.length,
//               itemBuilder: (_, i) => UserCard(users[i]),
//             );
//           }
//
//           if (state is FeedFailure) return Center(child: Text("Error: ${state.error}"));
//
//           return Center(child: Text("No Data"));
//         },
//       ),
//     );
//   }
//
//   Widget _buildDrawer(BuildContext context) {
//     return Drawer(
//       child: FutureBuilder<User>(
//         future: _loggedInUserFuture,
//         builder: (ctx, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting)
//             return Center(child: CircularProgressIndicator());
//
//           if (snapshot.hasError)
//             return Center(child: Text("Error loading user"));
//
//           final loggedUser = snapshot.data!;
//
//           return ListView(
//             padding: EdgeInsets.zero,
//             children: [
//               UserAccountsDrawerHeader(
//                 currentAccountPicture: CircleAvatar(
//                   backgroundImage: (loggedUser.photos.isNotEmpty &&
//                       loggedUser.photos.first.photoUrl.isNotEmpty)
//                       ? NetworkImage("${BASE_URL}${loggedUser.photos.first.photoUrl}")
//                       : AssetImage("assets/default_user.png") as ImageProvider,
//                 ),
//                 accountName: Text(loggedUser.fullname),
//                 accountEmail: Text(loggedUser.email),
//                 onDetailsPressed: () {
//                   Navigator.pop(context);   // Close drawer
//                   Navigator.pushNamed(
//                     context,
//                     '/profile',
//                     arguments: loggedUser.id,    // Pass userId
//                   );
//                 },
//               ),
//
//               ListTile(
//                 leading: Icon(Icons.person),
//                 title: Text("Profile"),
//                 onTap: () {
//                   Navigator.pop(context);
//                   Navigator.pushNamed(context, '/profile', arguments: loggedUser.id);
//                 },
//               ),
//               ListTile(
//                 leading: Icon(Icons.message),
//                 title: Text("Messages"),
//                 onTap: () {
//                   Navigator.pop(context);
//                   Navigator.pushNamed(context, '/messages', arguments: loggedUser.id);
//                 },
//               ),
//
//               ListTile(
//                 leading: Icon(Icons.settings),
//                 title: Text("Settings"),
//                 onTap: () {
//                   // Navigate to settings
//                 },
//               ),
//               Divider(),
//               // ListTile(
//               //   leading: Icon(Icons.logout, color: Colors.red),
//               //   title: Text("Logout", style: TextStyle(color: Colors.red)),
//               //   onTap: () {
//               //     Navigator.pushReplacementNamed(context, '/login');
//               //   },
//               // ),
//               ListTile(
//                 leading: Icon(Icons.logout, color: Colors.red),
//                 title: Text(
//                   "Logout",
//                   style: TextStyle(color: Colors.red),
//                 ),
//
//                 onTap: () async {
//                   final prefs = await SharedPreferences.getInstance();
//
//                   await prefs.remove("token");
//                   await prefs.remove("userId");
//
//                   ApiService().dio.options.headers.remove("Authorization");
//
//                   Navigator.pushNamedAndRemoveUntil(
//                     context,
//                     '/login',
//                         (route) => false,
//                   );
//                 },
//                 // onTap: () async {
//                 //
//                 //   // Clear saved token/user data
//                 //   final prefs = await SharedPreferences.getInstance();
//                 //
//                 //   await prefs.clear();
//                 //
//                 //   // Navigate to login and remove all previous screens
//                 //   Navigator.pushNamedAndRemoveUntil(
//                 //     context,
//                 //     '/login',
//                 //         (route) => false,
//                 //   );
//                 // },
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';


import 'filter_screen.dart';
import 'message_list_screen.dart';
import '../../services/socket_service.dart';

class FeedScreen extends StatefulWidget {
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  int userId = 1;
  int visitCount = 0;
  int messageCount = 0;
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
    // ✅ ALWAYS CONNECT SOCKET WITH AUTH
    SocketService().connect(userId);

    BlocProvider.of<FeedBloc>(context).add(
      LoadFeed(userId),
    );

    _loggedInUserFuture = fetchLoggedInUser(userId);
    loadVisitCount();
    loadMessageCount();
    _isLoaded = true;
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
    } catch (e) {
      print(e);
    }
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
    } catch (e) {
      print(e);
    }
  }

  // Future<void> loadVisitCount() async {
  //   try {
  //     final res = await ApiService().get(
  //       "/api/profile-visits/count/$userId",
  //     );
  //
  //     setState(() {
  //       visitCount = res.data["count"] ?? 0;
  //     });
  //
  //   } catch (e) {
  //     print(e);
  //   }
  // }
  // void didChangeDependencies() async {
  //   super.didChangeDependencies();
  //
  //   if (_isLoaded) return;
  //
  //   final arg = ModalRoute.of(context)?.settings.arguments;
  //
  //   if (arg != null && arg is int) {
  //     userId = arg;
  //   } else {
  //     final prefs = await SharedPreferences.getInstance();
  //     userId = prefs.getInt('userId') ?? 1;
  //     SocketService().connect(userId);
  //   }
  //
  //   BlocProvider.of<FeedBloc>(context).add(
  //     LoadFeed(userId),
  //   );
  //
  //   _loggedInUserFuture = fetchLoggedInUser(userId);
  //
  //   _isLoaded = true;
  // }

  Future<User> fetchLoggedInUser(int id) async {
    try {
      final res = await ApiService().get('/api/users/$id');

      return User.fromJson(res.data);
    } catch (e) {
      print("Error fetching logged-in user: $e");
      throw e;
    }
  }

  Future<void> applyFilters(
      Map<String, dynamic> filters,
      ) async {

    if (filters['ageRange'] == null ||
        filters['lookingFor'] == null) {
      return;
    }

    final minAge =
    filters['ageRange'].start.round();

    final maxAge =
    filters['ageRange'].end.round();

    final lookingFor =
    filters['lookingFor'].toString();

    final onlineOnly =
        filters['onlineOnly'] ?? false;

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

      final usersData =
      res.data['users'] as List;

      print("FILTER RESPONSE:");
      print(res.data);
      List<User> filteredUsers =
      usersData
          .map((u) => User.fromJson(u))
          .toList();

      // ✅ HIDE OFFLINE USERS
      if (onlineOnly == true) {

        filteredUsers = filteredUsers
            .where((user) =>
        user.isOnline == true)
            .toList();
      }

      print("======= FINAL USERS =======");

      for (var user in filteredUsers) {

        print(
            "${user.fullname} -> ${user.isOnline}"
        );
      }

      BlocProvider.of<FeedBloc>(context).add(
        UpdateFilteredFeed(filteredUsers),
      );

    } catch (e) {

      print("Error applying filters: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Failed to fetch filtered users",
          ),
        ),
      );
    }
  }

  // Future<void> applyFilters(
  //     Map<String, dynamic> filters,
  //     ) async {
  //
  //   if (filters['ageRange'] == null ||
  //       filters['lookingFor'] == null) {
  //     return;
  //   }
  //
  //   final minAge =
  //   filters['ageRange'].start.round();
  //
  //   final maxAge =
  //   filters['ageRange'].end.round();
  //
  //   final lookingFor =
  //   filters['lookingFor']
  //       .toString();
  //
  //   // ✅ ADD THIS
  //   final onlineOnly =
  //       filters['onlineOnly'] ?? false;
  //
  //   try {
  //
  //     final res = await ApiService().get(
  //       '/api/feed/filter',
  //
  //       queryParameters: {
  //         'minAge': minAge,
  //         'maxAge': maxAge,
  //         'lookingFor': lookingFor,
  //         'excludeUserId': userId,
  //
  //         // ✅ ADD THIS
  //         'onlineOnly': onlineOnly,
  //       },
  //     );
  //
  //     final usersData = res.data['users'] as List;
  //
  //     final filteredUsers =
  //     usersData
  //         .map((u) => User.fromJson(u))
  //         .toList();
  //
  //     BlocProvider.of<FeedBloc>(context).add(
  //       UpdateFilteredFeed(filteredUsers),
  //     );
  //
  //   } catch (e) {
  //
  //     print("Error applying filters: $e");
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           "Failed to fetch filtered users",
  //         ),
  //       ),
  //     );
  //   }
  // }

  // Future<void> applyFilters(
  //     Map<String, dynamic> filters,
  //     ) async {
  //   if (filters['ageRange'] == null ||
  //       filters['lookingFor'] == null) {
  //     return;
  //   }
  //
  //   final minAge = filters['ageRange'].start.round();
  //   final maxAge = filters['ageRange'].end.round();
  //
  //   final lookingFor =
  //   filters['lookingFor'].toString().toLowerCase();
  //
  //   try {
  //     final res = await ApiService().get(
  //       '/api/feed/filter',
  //       queryParameters: {
  //         'minAge': minAge,
  //         'maxAge': maxAge,
  //         'lookingFor': lookingFor,
  //         'excludeUserId': userId,
  //         'onlineOnly': onlineOnly,
  //       },
  //     );
  //
  //     final usersData = res.data['users'] as List;
  //
  //     final filteredUsers =
  //     usersData.map((u) => User.fromJson(u)).toList();
  //
  //     BlocProvider.of<FeedBloc>(context).add(
  //       UpdateFilteredFeed(filteredUsers),
  //     );
  //   } catch (e) {
  //     print("Error applying filters: $e");
  //
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(
  //           "Failed to fetch filtered users",
  //         ),
  //       ),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFAF3E7),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,

        title: Text(
          "Discover",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF800020),
          ),
        ),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Color(0xFFF1E4CF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: Icon(
                  Icons.tune_rounded,
                  color: Color(0xFF800020),
                ),
                onPressed: () async {
                  final filters = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FilterScreen(),
                    ),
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

      floatingActionButton: Stack(
        clipBehavior: Clip.none,
        children: [
          FloatingActionButton(
            backgroundColor: const Color(0xFF800020),
            child: const Icon(
              Icons.chat_bubble,
              color: Colors.white,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MessagesListScreen(),
                ),
              ).then((_) => loadMessageCount());
            },
          ),
          if (messageCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  messageCount > 99 ? '99+' : messageCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),

      body: BlocBuilder<FeedBloc, FeedState>(
        builder: (ctx, state) {
          if (state is FeedLoading) {
            return Center(
              child: CircularProgressIndicator(
                color: Color(0xFF800020),
              ),
            );
          }

          if (state is FeedLoaded) {
            final users = state.users;

            if (users.isEmpty) {
              return RefreshIndicator(
                color: const Color(0xFF800020),
                onRefresh: () async {
                  BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
                  await loadMessageCount();
                  await loadVisitCount();
                },
                child: ListView(
                  children: const [
                    SizedBox(height: 220),
                    Center(
                      child: Text(
                        "No users found",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              color: const Color(0xFF800020),
              onRefresh: () async {
                BlocProvider.of<FeedBloc>(context).add(LoadFeed(userId));
                await loadMessageCount();
                await loadVisitCount();
              },
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                separatorBuilder: (_, __) => const SizedBox(height: 18),
                itemCount: users.length,
                itemBuilder: (_, i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    child: UserCard(users[i]),
                  );
                },
              ),
            );
          }

          if (state is FeedFailure) {
            return Center(
              child: Text(
                "Error: ${state.error}",
              ),
            );
          }

          return Center(
            child: Text("No Data"),
          );
        },
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: FutureBuilder<User>(
        future: _loggedInUserFuture,

        builder: (ctx, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text("Error loading user"),
            );
          }

          final loggedUser = snapshot.data!;

          return SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [

                  // ================= HEADER =================

                  Container(
                    width: double.infinity,

                    padding: EdgeInsets.only(
                      top: 30,
                      left: 20,
                      right: 20,
                      bottom: 25,
                    ),

                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF800020),
                          Color(0xFFC9A66B),
                        ],
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Stack(
                          children: [

                            CircleAvatar(
                              radius: 34,
                              backgroundColor: Colors.white,

                              child: CircleAvatar(
                                radius: 31,

                                backgroundImage:
                                (loggedUser.photos.isNotEmpty &&
                                    loggedUser.photos.first.photoUrl.isNotEmpty)
                                    ? NetworkImage(
                                  "${BASE_URL}${loggedUser.photos.first.photoUrl}",
                                )
                                    : const AssetImage(
                                  "assets/default_user.png",
                                ) as ImageProvider,
                              ),
                            ),

                            // ✅ ONLINE / OFFLINE DOT
                            Positioned(
                              bottom: 2,
                              right: 2,

                              child: Container(
                                width: 16,
                                height: 16,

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
                        )
                        // CircleAvatar(
                        //   radius: 34,
                        //
                        //   backgroundColor: Colors.white,
                        //
                        //   child: CircleAvatar(
                        //     radius: 31,
                        //
                        //     backgroundImage:
                        //     (loggedUser.photos.isNotEmpty &&
                        //         loggedUser
                        //             .photos
                        //             .first
                        //             .photoUrl
                        //             .isNotEmpty)
                        //         ? NetworkImage(
                        //       "${BASE_URL}${loggedUser.photos.first.photoUrl}",
                        //     )
                        //         : const AssetImage(
                        //       "assets/default_user.png",
                        //     ) as ImageProvider,
                        //   ),
                        // ),

                        ,SizedBox(height: 14),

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
                                ),
                              ),
                            ),

                            if (loggedUser.isVerified)
                              Container(
                                padding: const EdgeInsets.all(2),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified,
                                  color: Color(0xFF800020),
                                  size: 18,
                                ),
                              ),
                          ],
                        ),
                        // Text(
                        //   loggedUser.fullname,
                        //
                        //   maxLines: 1,
                        //   overflow: TextOverflow.ellipsis,
                        //
                        //   style: TextStyle(
                        //     color: Colors.white,
                        //     fontSize: 22,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        // ),

                        SizedBox(height: 4),

                        Text(
                          loggedUser.email,

                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,

                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 10),

                  // ================= PROFILE =================

                  _drawerTile(
                    icon: Icons.person,
                    title: "Profile",
                    color: Color(0xFF800020),

                    onTap: () {
                      Navigator.pop(context);

                      Navigator.pushNamed(
                        context,
                        '/profile',
                        arguments: loggedUser.id,
                      );
                    },
                  ),

                  // ================= MESSAGES =================

                  _drawerTile(
                    icon: Icons.message,
                    title: "Messages",
                    color: const Color(0xFF800020),
                    badgeCount: messageCount,

                    onTap: () {
                      Navigator.pop(context);

                      Navigator.pushNamed(
                        context,
                        '/messages',
                        arguments: loggedUser.id,
                      ).then((_) {
                        loadMessageCount();
                      });
                    },
                  ),

                  // ================= SETTINGS =================

                  _drawerTile(
                    icon: Icons.settings,
                    title: "Settings",
                    color: Color(0xFFC9A66B),

                    onTap: () {
                      Navigator.pushNamed(context,

                        '/profile',
                        arguments: loggedUser.id,
                      );

                    },
                  ),

                  // ================= VISITED MY PAGE =================
                  _drawerTile(
                    icon: Icons.remove_red_eye,
                    title: "Visited My Page",
                    color: Colors.purple,
                    badgeCount: visitCount,
                    onTap: () async {

                      // Mark all visits as seen
                      await ApiService().put(
                        "/api/profile-visits/mark-seen/$userId",
                      );

                      // Remove badge immediately
                      setState(() {
                        visitCount = 0;
                      });

                      Navigator.pop(context);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VisitedUsersScreen(
                            userId: loggedUser.id,
                          ),
                        ),
                      ).then((_) {
                        // Reload count when returning
                        loadVisitCount();
                      });
                    },
                  ),
                  // _drawerTile(
                  //   icon: Icons.remove_red_eye,
                  //   title: "Visited My Page",
                  //   color: Colors.purple,
                  //   badgeCount: visitCount,
                  //
                  //   onTap: () {
                  //
                  //     Navigator.pop(context);
                  //
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(
                  //         builder: (_) => VisitedUsersScreen(
                  //           userId: loggedUser.id,
                  //         ),
                  //       ),
                  //     );
                  //   },
                  // ),

                  // ================= HELP & SUPPORT =================

                  _drawerTile(
                    icon: Icons.help_outline,
                    title: "Help & Support",
                    color: Colors.teal,

                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/help');
                    },
                  ),

                  // ================= PRIVACY POLICY =================

                  _drawerTile(
                    icon: Icons.privacy_tip_outlined,
                    title: "Privacy Policy",
                    color: Colors.blueGrey,

                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/privacy-policy');
                    },
                  ),

                  Divider(
                    thickness: 1,
                    indent: 16,
                    endIndent: 16,
                  ),

                  // ================= LOGOUT =================

                  _drawerTile(
                    icon: Icons.logout,
                    title: "Logout",
                    color: Colors.red,

                    onTap: () async {
                      final prefs =
                      await SharedPreferences.getInstance();

                      await prefs.remove("token");
                      await prefs.remove("userId");

                      SocketService().disconnect();
                      if (context.mounted) {
                        context.read<ChatCubit>().disconnectSocket();
                      }

                      // Sign out of Firebase + Google so the app does not
                      // restore the session on the next start.
                      try {
                        await FirebaseAuth.instance.signOut();
                        await GoogleSignIn().signOut();
                      } catch (_) {}

                      ApiService()
                          .dio
                          .options
                          .headers
                          .remove("Authorization");

                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                            (route) => false,
                      );
                    },
                  ),

                  SizedBox(height: 20),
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
    required Color color,
    required VoidCallback onTap,
    int badgeCount = 0,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius: BorderRadius.circular(14),

          onTap: onTap,

          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),

              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),

            child: Row(
              children: [

                Container(
                  padding: EdgeInsets.all(10),

                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: Icon(
                    icon,
                    color: color,
                  ),
                ),

                SizedBox(width: 14),

                Expanded(
                  child: Text(
                    title,

                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),

                // Icon(
                //   Icons.arrow_forward_ios,
                //   size: 16,
                //   color: Colors.grey,
                // ),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    if (badgeCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red,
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

                    const SizedBox(width: 8),

                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey,
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// class FeedScreen extends StatefulWidget {
//   @override
//   State<FeedScreen> createState() => _FeedScreenState();
// }
//
// class _FeedScreenState extends State<FeedScreen> {
//   int userId = 1;
//
//   late Future<User> _loggedInUserFuture;
//
//   bool _isLoaded = false;
//
//   @override
//   void initState() {
//     super.initState();
//
//     Future.microtask(() {
//       BlocProvider.of<FeedBloc>(context).add(
//         LoadFeed(userId),
//       );
//     });
//   }
//
//   @override
//   void didChangeDependencies() async {
//     super.didChangeDependencies();
//
//     if (_isLoaded) return;
//
//     final arg = ModalRoute.of(context)?.settings.arguments;
//
//     if (arg != null && arg is int) {
//       userId = arg;
//     } else {
//       final prefs = await SharedPreferences.getInstance();
//       userId = prefs.getInt('userId') ?? 1;
//     }
//
//     print("🔥 USER ID IN FEED: $userId");
//
//     BlocProvider.of<FeedBloc>(context).add(
//       LoadFeed(userId),
//     );
//
//     _loggedInUserFuture = fetchLoggedInUser(userId);
//
//     _isLoaded = true;
//   }
//
//   Future<User> fetchLoggedInUser(int id) async {
//     try {
//       final res = await ApiService().get('/api/users/$id');
//
//       return User.fromJson(res.data);
//     } catch (e) {
//       print("Error fetching logged-in user: $e");
//       throw e;
//     }
//   }
//
//   Future<void> applyFilters(
//       Map<String, dynamic> filters,
//       ) async {
//     if (filters['ageRange'] == null ||
//         filters['lookingFor'] == null) {
//       return;
//     }
//
//     final minAge = filters['ageRange'].start.round();
//     final maxAge = filters['ageRange'].end.round();
//
//     final lookingFor =
//     filters['lookingFor'].toString().toLowerCase();
//
//     try {
//       final res = await ApiService().get(
//         '/api/feed/filter',
//         queryParameters: {
//           'minAge': minAge,
//           'maxAge': maxAge,
//           'lookingFor': lookingFor,
//           'excludeUserId': userId,
//         },
//       );
//
//       final usersData = res.data['users'] as List;
//
//       final filteredUsers =
//       usersData.map((u) => User.fromJson(u)).toList();
//
//       BlocProvider.of<FeedBloc>(context).add(
//         UpdateFilteredFeed(filteredUsers),
//       );
//     } catch (e) {
//       print("Error applying filters: $e");
//
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             "Failed to fetch filtered users",
//           ),
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//
//       appBar: AppBar(
//         elevation: 0,
//         centerTitle: true,
//         backgroundColor: Colors.white,
//         foregroundColor: Colors.black,
//
//         title: Text(
//           "Discover",
//           style: TextStyle(
//             fontSize: 24,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//
//         actions: [
//           Padding(
//             padding: const EdgeInsets.only(right: 10),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade100,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: IconButton(
//                 icon: Icon(Icons.tune_rounded),
//                 onPressed: () async {
//                   final filters = await Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (_) => FilterScreen(),
//                     ),
//                   );
//
//                   if (filters != null) {
//                     applyFilters(filters);
//                   }
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//
//       drawer: _buildDrawer(context),
//
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: Color(0xFF800020),
//         child: Icon(
//           Icons.chat_bubble,
//           color: Colors.white,
//         ),
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (_) => MessagesListScreen(),
//             ),
//           );
//         },
//       ),
//
//       body: BlocBuilder<FeedBloc, FeedState>(
//         builder: (ctx, state) {
//           if (state is FeedLoading) {
//             return Center(
//               child: CircularProgressIndicator(),
//             );
//           }
//
//           if (state is FeedLoaded) {
//             final users = state.users;
//
//             if (users.isEmpty) {
//               return Center(
//                 child: Text(
//                   "No users found",
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               );
//             }
//
//             return ListView.separated(
//               padding: EdgeInsets.all(16),
//
//               separatorBuilder: (_, __) =>
//                   SizedBox(height: 18),
//
//               itemCount: users.length,
//
//               itemBuilder: (_, i) {
//                 return AnimatedContainer(
//                   duration: Duration(milliseconds: 300),
//
//                   child: UserCard(users[i]),
//                 );
//               },
//             );
//           }
//
//           if (state is FeedFailure) {
//             return Center(
//               child: Text(
//                 "Error: ${state.error}",
//               ),
//             );
//           }
//
//           return Center(
//             child: Text("No Data"),
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildDrawer(BuildContext context) {
//     return Drawer(
//       child: FutureBuilder<User>(
//         future: _loggedInUserFuture,
//         builder: (ctx, snapshot) {
//           if (snapshot.connectionState ==
//               ConnectionState.waiting) {
//             return Center(
//               child: CircularProgressIndicator(),
//             );
//           }
//
//           if (snapshot.hasError) {
//             return Center(
//               child: Text("Error loading user"),
//             );
//           }
//
//           final loggedUser = snapshot.data!;
//
//           return SafeArea(
//               child: SingleChildScrollView(
//               child: Column(
//               children: [
//
//                 // ================= HEADER =================
//
//                 Container(
//                   width: double.infinity,
//                   padding: EdgeInsets.only(
//                     top: 30,
//                     left: 20,
//                     right: 20,
//                     bottom: 20,
//                   ),
//
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         Colors.pink,
//                         Colors.orange,
//                       ],
//                     ),
//                   ),
//
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//
//                       CircleAvatar(
//                         radius: 32,
//
//                         backgroundImage:
//                         (loggedUser.photos.isNotEmpty &&
//                             loggedUser.photos.first.photoUrl.isNotEmpty)
//                             ? NetworkImage(
//                           "${BASE_URL}${loggedUser.photos.first.photoUrl}",
//                         )
//                             : const AssetImage(
//                           "assets/default_user.png",
//                         ) as ImageProvider,
//                       ),
//
//                       SizedBox(height: 10),
//
//                       Text(
//                         loggedUser.fullname,
//
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//
//                       SizedBox(height: 4),
//
//                       Text(
//                         loggedUser.email,
//
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//
//                         style: TextStyle(
//                           color: Colors.white70,
//                           fontSize: 13,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // DrawerHeader(
//                 //   decoration: BoxDecoration(
//                 //     gradient: LinearGradient(
//                 //       colors: [
//                 //         Colors.pink,
//                 //         Colors.orange,
//                 //       ],
//                 //     ),
//                 //   ),
//                 //
//                 //   child: Column(
//                 //     crossAxisAlignment:
//                 //     CrossAxisAlignment.start,
//                 //
//                 //     mainAxisAlignment:
//                 //     MainAxisAlignment.center,
//                 //
//                 //     children: [
//                 //       CircleAvatar(
//                 //         radius: 38,
//                 //
//                 //         backgroundImage:
//                 //         (loggedUser.photos.isNotEmpty &&
//                 //             loggedUser.photos.first.photoUrl
//                 //                 .isNotEmpty)
//                 //             ? NetworkImage(
//                 //           "${BASE_URL}${loggedUser.photos.first.photoUrl}",
//                 //         )
//                 //             : AssetImage(
//                 //           "assets/default_user.png",
//                 //         ) as ImageProvider,
//                 //       ),
//                 //
//                 //       SizedBox(height: 12),
//                 //
//                 //       Text(
//                 //         loggedUser.fullname,
//                 //
//                 //         style: TextStyle(
//                 //           color: Colors.white,
//                 //           fontSize: 22,
//                 //           fontWeight: FontWeight.bold,
//                 //         ),
//                 //       ),
//                 //
//                 //       SizedBox(height: 4),
//                 //
//                 //       Text(
//                 //         loggedUser.email,
//                 //
//                 //         style: TextStyle(
//                 //           color: Colors.white70,
//                 //         ),
//                 //       ),
//                 //     ],
//                 //   ),
//                 // ),
//
//                 // ================= PROFILE =================
//
//                 _drawerTile(
//                   icon: Icons.person,
//                   title: "Profile",
//                   color: Color(0xFF800020),
//
//                   onTap: () {
//                     Navigator.pop(context);
//
//                     Navigator.pushNamed(
//                       context,
//                       '/profile',
//                       arguments: loggedUser.id,
//                     );
//                   },
//                 ),
//
//                 // ================= MESSAGES =================
//
//                 _drawerTile(
//                   icon: Icons.message,
//                   title: "Messages",
//                   color: Colors.pink,
//
//                   onTap: () {
//                     Navigator.pop(context);
//
//                     Navigator.pushNamed(
//                       context,
//                       '/messages',
//                       arguments: loggedUser.id,
//                     );
//                   },
//                 ),
//
//                 // ================= SETTINGS =================
//
//                 _drawerTile(
//                   icon: Icons.settings,
//                   title: "Settings",
//                   color: Colors.orange,
//
//                   onTap: () {},
//                 ),
//
//                 Divider(),
//
//                 // ================= LOGOUT =================
//
//                 _drawerTile(
//                   icon: Icons.logout,
//                   title: "Logout",
//                   color: Colors.red,
//
//                   onTap: () async {
//                     final prefs =
//                     await SharedPreferences.getInstance();
//
//                     await prefs.remove("token");
//                     await prefs.remove("userId");
//
//                     ApiService()
//                         .dio
//                         .options
//                         .headers
//                         .remove("Authorization");
//
//                     Navigator.pushNamedAndRemoveUntil(
//                       context,
//                       '/login',
//                           (route) => false,
//                     );
//                   },
//                 ),
//               ],
//             ),
//           ));
//         },
//       ),
//     );
//   }
//
//   Widget _drawerTile({
//     required IconData icon,
//     required String title,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return ListTile(
//       contentPadding: EdgeInsets.symmetric(
//         horizontal: 20,
//         vertical: 4,
//       ),
//
//       leading: Container(
//         padding: EdgeInsets.all(10),
//
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(12),
//         ),
//
//         child: Icon(
//           icon,
//           color: color,
//         ),
//       ),
//
//       title: Text(
//         title,
//
//         style: TextStyle(
//           fontWeight: FontWeight.w600,
//           fontSize: 16,
//         ),
//       ),
//
//       trailing: Icon(
//         Icons.arrow_forward_ios,
//         size: 16,
//       ),
//
//       onTap: onTap,
//     );
//   }
// }

