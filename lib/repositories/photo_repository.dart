import 'dart:io';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

class PhotoRepository {
  final ApiService api = ApiService();

  Future<Map<String, dynamic>> uploadPhotos(int userId, List<File> files, {bool replace = false}) async {
    final form = FormData();
    for (var f in files) {
      form.files.add(MapEntry(
        'photos',
        await MultipartFile.fromFile(f.path, filename: f.path.split('/').last),
      ));
    }
    final res = await api.postForm('/photos/upload/$userId${replace ? '?replace=true' : ''}', form, options: Options(headers: {'Content-Type': 'multipart/form-data'}));
    return res.data;
  }
}
