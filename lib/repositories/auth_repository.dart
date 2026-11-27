import 'package:dio/dio.dart';
import '../services/api_service.dart';

class AuthRepository {
  final ApiService api = ApiService();

  Future<Map<String, dynamic>> signup(Map<String, dynamic> body) async {
    final res = await api.post('/auth/signup', data: body);
    return res.data;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await api.post('/auth/login', data: {'email': email, 'password': password});
    return res.data;
  }
}
