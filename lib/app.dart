import 'package:eufl/ui/screens/complete_profile_screen.dart';
import 'package:eufl/ui/screens/edit_profile_screen.dart';
import 'package:eufl/ui/screens/message_list_screen.dart';
import 'package:eufl/ui/screens/profile_screen.dart';
import 'package:eufl/ui/screens/selfie_verification_screen.dart';
import 'package:eufl/ui/screens/privacy_policy_screen.dart';
import 'package:eufl/ui/screens/help_support_screen.dart';
import 'package:eufl/ui/screens/auth_gate.dart';
import 'package:flutter/material.dart';
import 'ui/theme/app_theme.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/signup_screen.dart';
import 'ui/screens/upload_photos_screen.dart';
import 'ui/screens/feed_screen.dart';

import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'ui/screens/login_screen.dart';
import 'ui/screens/signup_screen.dart';
import 'ui/screens/upload_photos_screen.dart';
import 'ui/screens/feed_screen.dart';
import 'ui/screens/message_list_screen.dart';
import 'ui/screens/profile_screen.dart';
import 'ui/screens/edit_profile_screen.dart';
import 'ui/screens/selfie_verification_screen.dart';

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  @override
  void initState() {
    super.initState();

    // ✅ FOREGROUND NOTIFICATION
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("📩 Foreground message: ${message.notification?.title}");

      // 👉 You can show Snackbar here if needed
    });

    // ✅ WHEN USER TAPS NOTIFICATION
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📲 Notification clicked");

      final senderId = message.data['senderId'];

      // 👉 Navigate to chat screen
      Navigator.pushNamed(
        context,
        '/messages',
        arguments: senderId,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Dating App",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,

      home: const AuthGate(),

      routes: {
        '/selfie-verification': (_) => SelfieVerificationScreen(),
        '/login': (_) => LoginScreen(),
        '/complete-profile': (_) => CompleteProfileScreen(),
        '/signup': (_) => SignupScreen(),
        '/upload': (_) => UploadPhotosScreen(),
        '/feed': (_) => FeedScreen(),
        '/messages': (context) => MessagesListScreen(),
        '/profile': (context) => ProfileScreen(),
        '/edit-profile': (context) => EditProfileScreen(),
        '/privacy-policy': (_) => const PrivacyPolicyScreen(),
        '/help': (_) => const HelpSupportScreen(),
      },
    );
  }
}
// class MyApp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: "Dating App",
//       theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
//       home: LoginScreen(),
//       routes: {
//         '/selfie-verification': (_) => SelfieVerificationScreen(),
//         '/login': (_) => LoginScreen(),
//         '/signup': (_) => SignupScreen(),
//         '/upload': (_) => UploadPhotosScreen(),
//         '/feed': (_) => FeedScreen(),
//         '/messages': (context) => MessagesListScreen(),
//         '/profile': (context) => ProfileScreen(),
//         '/edit-profile': (context) => EditProfileScreen(),
//
//       },
//     );
//   }
// }
