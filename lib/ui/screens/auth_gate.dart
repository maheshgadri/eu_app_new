import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/api_service.dart';
import '../../services/connectivity_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_states.dart';

/// First screen of the app. Firebase keeps the Google session on the device,
/// so if the user is still signed in we skip the login screen and send them to
/// the right onboarding step (or the feed).
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate>
    with SingleTickerProviderStateMixin {
  bool _offlineBlocked = false;
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    // Navigating inside initState (while the tree is still building) crashes
    // with "setState() called during build", so wait for the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreSession());
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _go(String route, {Object? arguments}) {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, route, arguments: arguments);
  }

  Future<void> _restoreSession() async {
    if (mounted && _offlineBlocked) {
      setState(() => _offlineBlocked = false);
    }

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

      if (ConnectivityService.isNetworkError(e)) {
        ConnectivityService().markOffline();
      }

      // Offline / server down: open cached feed if available, else show offline retry
      final savedId = prefs.getInt('userId');
      if (savedId != null) {
        _go('/feed', arguments: savedId);
      } else if (mounted) {
        setState(() => _offlineBlocked = true);
      }
    } catch (e) {
      if (ConnectivityService.isNetworkError(e)) {
        ConnectivityService().markOffline();
        final savedId = prefs.getInt('userId');
        if (savedId != null) {
          _go('/feed', arguments: savedId);
        } else if (mounted) {
          setState(() => _offlineBlocked = true);
        }
      } else {
        _go('/login');
      }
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
    if (_offlineBlocked) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: NoInternetView(onRetry: _restoreSession),
      );
    }

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1.06).animate(
                  CurvedAnimation(
                    parent: _pulseController,
                    curve: Curves.easeInOut,
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.accent, width: 1.5),
                  ),
                  child: Image.asset(
                    'assets/images/splash_logo.png',
                    width: 82,
                    height: 82,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'AsianLoveDate',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontFamilyFallback: AppColors.serif,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Real People. Meaningful Connections.',
                style: TextStyle(
                  color: AppColors.creamDeep.withValues(alpha: 0.85),
                  fontSize: 13.5,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
