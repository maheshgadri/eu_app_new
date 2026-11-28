  import 'package:dio/dio.dart';
  import '../common/constants.dart';

  class ApiService {
    final Dio dio;
    ApiService._internal(this.dio);
    static final ApiService _instance = ApiService._internal(Dio(BaseOptions(baseUrl: BASE_URL)));
    factory ApiService() => _instance;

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



