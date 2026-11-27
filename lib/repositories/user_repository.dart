import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../services/api_service.dart';

class UserRepository {
  final ApiService api = ApiService();

  Future<User> getUserById(int id) async {
    final res = await api.get('/api/users/$id');

    final data = res.data;

    return User.fromJson(data);
  }
}
