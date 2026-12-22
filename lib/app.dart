import 'package:eufl/ui/screens/chat_screen.dart';
import 'package:eufl/ui/screens/complete_profile_screen.dart';
import 'package:eufl/ui/screens/edit_profile_screen.dart';
import 'package:eufl/ui/screens/message_list_screen.dart';
import 'package:eufl/ui/screens/profile_screen.dart';
import 'package:eufl/ui/screens/selfie_verification_screen.dart';
import 'package:eufl/ui/screens/privacy_policy_screen.dart';
import 'package:eufl/ui/screens/help_support_screen.dart';
import 'package:eufl/ui/screens/auth_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'common/app_keys.dart';
import 'services/api_service.dart';
import 'ui/theme/app_theme.dart';
import 'ui/widgets/app_states.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/signup_screen.dart';
import 'ui/screens/upload_photos_screen.dart';
import 'ui/screens/feed_screen.dart';

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();

    // Sync rotated FCM tokens automatically.
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      try {
        if (FirebaseAuth.instance.currentUser == null) return;
        final prefs = await SharedPreferences.getInstance();
        final userId = prefs.getInt('userId');
        if (userId != null) {
          await ApiService().post(
            '/auth/save-token',
            data: {'userId': userId, 'fcmToken': newToken},
          );
        }
      } catch (_) {}
    });

    // ✅ FOREGROUND NOTIFICATION
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ??
          message.data['senderName']?.toString() ??
          'New message';
      final body = message.notification?.body ?? '';
      print("📩 Foreground message: $title");

      scaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (body.isNotEmpty)
                Text(
                  body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
          action: SnackBarAction(
            label: 'View',
            textColor: AppColors.accent,
            onPressed: () => _openNotificationChat(message),
          ),
        ),
      );
    });

    // ✅ WHEN USER TAPS NOTIFICATION (background -> foreground)
    FirebaseMessaging.onMessageOpenedApp.listen(_openNotificationChat);

    // ✅ WHEN APP LAUNCHES FROM TERMINATED STATE VIA NOTIFICATION
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _openNotificationChat(message);
        });
      }
    });
  }

  Future<void> _openNotificationChat(RemoteMessage message) async {
    final senderId = int.tryParse(message.data['senderId']?.toString() ?? '');
    final senderName = message.data['senderName']?.toString() ??
        message.notification?.title ??
        'Chat';
    final prefs = await SharedPreferences.getInstance();
    final currentUserId = prefs.getInt('userId');

    if (senderId != null && currentUserId != null) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            currentUserId: currentUserId,
            receiverId: senderId,
            receiverName: senderName,
          ),
        ),
      );
    } else if (currentUserId != null) {
      navigatorKey.currentState?.pushNamed('/messages', arguments: currentUserId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: scaffoldMessengerKey,
      title: "AsianLoveDate",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) {
        return Column(
          children: [
            const OfflineBanner(),
            Expanded(child: child ?? const SizedBox.shrink()),
          ],
        );
      },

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
