import '../models/user.dart';
import '../services/api_service.dart';

class FeedRepository {
  final ApiService api = ApiService();

  Future<List<User>> fetchFeed(int userId) async {
    final res = await api.get('/feed/\$userId'.replaceAll('\$userId', userId.toString()));
    final List list = res.data['users'] ?? res.data;
    return list.map((e) => User.fromJson(e)).cast<User>().toList();
  }
}
