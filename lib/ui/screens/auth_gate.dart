import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_service.dart';
import '../theme/app_theme.dart';

/// First screen of the app. Firebase keeps the Google session on the device,
/// so if the user is still signed in we skip the login screen and send them to
/// the right onboarding step (or the feed).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    // Navigating inside initState (while the tree is still building) crashes
    // with "setState() called during build", so wait for the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  void _go(String route, {Object? arguments}) {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route, arguments: arguments);
  }

  Future<void> _restoreSession() async {
    final user = FirebaseAuth.instance.currentUser;

    // Never signed in (or signed out) -> login screen
    if (user == null) {
      _go('/login');
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    try {
      // Fresh Firebase token (auto-refreshed if expired), then ask our backend
      // who this is and which onboarding step they are on.
      final token = await user.getIdToken(true);
      if (token == null || token.isEmpty) {
        await _clearSession(prefs);
        _go('/login');
        return;
      }

      ApiService().setAuthToken(token);

      final res = await ApiService().post(
        '/auth/firebase-login',
        data: {'restore': true},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final data = Map<String, dynamic>.from(res.data);
      final int userId = data['userId'];

      await prefs.setInt('userId', userId);
      await prefs.setString('fullname', data['fullname'] ?? '');
      await prefs.setString('email', data['email'] ?? '');

      // Keep FCM token fresh on app restart too.
      try {
        final fcmToken = await FirebaseMessaging.instance.getToken();
        if (fcmToken != null && fcmToken.isNotEmpty) {
          await ApiService().post(
            '/auth/save-token',
            data: {'userId': userId, 'fcmToken': fcmToken},
          );
        }
      } catch (_) {}

      switch (data['next_step'] ?? 'home') {
        case 'complete_profile':
          _go('/complete-profile', arguments: userId);
          break;
        case 'upload_photos':
          _go('/upload',
              arguments: {'userId': userId, 'onboarding': true});
          break;
        case 'selfie':
        case 'manual_review':
        case 'rejected':
          _go('/selfie-verification',
              arguments: {'userId': userId, 'onboarding': true});
          break;
        default:
          _go('/feed', arguments: userId);
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;

      if (code == 401) {
        // Session invalid or account deleted from MySQL -> sign out of Firebase/Google too.
        await _clearSession(prefs);
        _go('/login');
        return;
      }

      // Offline / server down: keep the user signed in and open the app
      final savedId = prefs.getInt('userId');
      if (savedId != null) {
        _go('/feed', arguments: savedId);
      } else {
        _go('/login');
      }
    } catch (_) {
      _go('/login');
    }
  }

  Future<void> _clearSession(SharedPreferences prefs) async {
    ApiService().dio.options.headers.remove('Authorization');
    await FirebaseAuth.instance.signOut();
    try {
      await GoogleSignIn().signOut();
    } catch (_) {}
    await prefs.remove('token');
    await prefs.remove('userId');
    await prefs.remove('fullname');
    await prefs.remove('email');
    await prefs.remove('profilePic');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: const Center(
          child: Icon(Icons.favorite, color: AppColors.accent, size: 64),
        ),
      ),
    );
  }
}
