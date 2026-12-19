import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../common/constants.dart';

/// Tracks device internet reachability across the app without external plugins.
class ConnectivityService {
  ConnectivityService._internal();
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;

  final ValueNotifier<bool> isOffline = ValueNotifier<bool>(false);
  Timer? _timer;

  void startMonitoring() {
    checkConnection();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 8), (_) {
      checkConnection();
    });
  }

  void stopMonitoring() {
    _timer?.cancel();
    _timer = null;
  }

  void markOffline() {
    if (!isOffline.value) {
      isOffline.value = true;
    }
  }

  void markOnline() {
    if (isOffline.value) {
      isOffline.value = false;
    }
  }

  Future<bool> checkConnection() async {
    final host = Uri.tryParse(BASE_URL)?.host;
    final targets = <String>[
      if (host != null && host.isNotEmpty) host,
      'google.com',
    ];

    for (final target in targets) {
      try {
        final result = await InternetAddress.lookup(target)
            .timeout(const Duration(seconds: 3));
        if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
          markOnline();
          return true;
        }
      } catch (_) {}
    }

    markOffline();
    return false;
  }

  static bool isNetworkError(Object error) {
    if (error is SocketException) return true;
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionError:
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return true;
        case DioExceptionType.unknown:
          return error.error is SocketException ||
              error.toString().contains('SocketException') ||
              error.toString().contains('Failed host lookup');
        default:
          return false;
      }
    }
    final text = error.toString();
    return text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Network is unreachable') ||
        text.contains('Connection refused') ||
        text.contains('connectionError');
  }
}
