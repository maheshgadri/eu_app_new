import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../common/app_keys.dart';
import '../common/constants.dart';
import 'connectivity_service.dart';

class ApiService {
  final Dio dio;
  bool _handlingUnauthorized = false;

  ApiService._internal(this.dio) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final fbUser = FirebaseAuth.instance.currentUser;
          if (fbUser != null) {
            try {
              final token = await fbUser.getIdToken();
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
            } catch (_) {}
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          ConnectivityService().markOnline();
          handler.next(response);
        },
        onError: (err, handler) async {
          if (ConnectivityService.isNetworkError(err)) {
            ConnectivityService().markOffline();
          } else {
            ConnectivityService().markOnline();
          }

          final status = err.response?.statusCode;
          final path = err.requestOptions.path;
          final fbUser = FirebaseAuth.instance.currentUser;

          if (status == 401 &&
              fbUser != null &&
              !path.contains('/auth/firebase-login')) {
            // Retry once with a force-refreshed Firebase token before signing out.
            if (err.requestOptions.extra['_retried'] != true) {
              try {
                final freshToken = await fbUser.getIdToken(true);
                if (freshToken != null && freshToken.isNotEmpty) {
                  setAuthToken(freshToken);
                  err.requestOptions.headers['Authorization'] =
                      'Bearer $freshToken';
                  err.requestOptions.extra['_retried'] = true;
                  final response = await dio.fetch(err.requestOptions);
                  return handler.resolve(response);
                }
              } on DioException catch (retryErr) {
                if (retryErr.response?.statusCode == 401) {
                  await _forceSignOutToLogin();
                }
                return handler.next(retryErr);
              } catch (_) {}
            } else {
              await _forceSignOutToLogin();
            }
          }

          handler.next(err);
        },
      ),
    );
  }

  static final ApiService _instance = ApiService._internal(
    Dio(
      BaseOptions(
        baseUrl: BASE_URL,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
      ),
    ),
  );
  factory ApiService() => _instance;

  Future<void> _forceSignOutToLogin() async {
    if (_handlingUnauthorized) return;
    _handlingUnauthorized = true;
    try {
      dio.options.headers.remove('Authorization');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('userId');
      await prefs.remove('fullname');
      await prefs.remove('email');
      await prefs.remove('profilePic');
      await FirebaseAuth.instance.signOut();
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
      navigatorKey.currentState
          ?.pushNamedAndRemoveUntil('/login', (_) => false);
    } finally {
      _handlingUnauthorized = false;
    }
  }

  void setAuthToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

    Future<Response> post(String path, {dynamic data, Options? options}) => dio.post(path, data: data, options: options);
    Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) => dio.get(path, queryParameters: queryParameters);
    Future<Response> postForm(String path, FormData data, {Options? options}) => dio.post(path, data: data, options: options);

    // ✅ Add this
    Future<Response> put(String path, {dynamic data, Options? options}) =>
        dio.put(path, data: data, options: options);


    Future<Response> delete(String path, {Options? options}) =>
        dio.delete(path, options: options);



    Future<Response> blockUser(int blockerId, int blockedId) {
      return post(
        "/api/block/block",
        data: {
          "blocker_id": blockerId,
          "blocked_id": blockedId,
        },
      );
    }

    Future<bool> checkBlocked(int user1, int user2) async {
      final res = await ApiService().get(
        "/api/block/check",
        queryParameters: {
          "user1": user1,
          "user2": user2,
        },
      );

      return res.data["blocked"] == true;
    }

    // 🔥 SWIPE API
    Future<Response> swipeUser(int swiperId, int swipedId, String action) {
      return post(
        "/swipe",
        data: {
          "swiper_id": swiperId,
          "swiped_id": swipedId,
          "action": action,
        },
      );
    }

    Future<void> acceptRequest(int conversationId, int userId) async {
      await dio.post(
        "/api/chat/accept",
        data: {
          "conversation_id": conversationId,
          "user_id": userId,
        },
      );
    }
    // Future<Response> unblockUser(int blockerId, int blockedId) {
    //   return delete(
    //     "/api/block/unblock",
    //     options: Options(
    //       data: {
    //         "blocker_id": blockerId,
    //         "blocked_id": blockedId,
    //       },
    //     ),
    //   );
    // }

  }



