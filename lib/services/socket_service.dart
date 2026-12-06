import 'package:firebase_auth/firebase_auth.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../common/constants.dart';

class SocketService {
  static final SocketService _instance = SocketService._internal();

  factory SocketService() => _instance;

  SocketService._internal();

  IO.Socket? socket;
  final List<void Function(Map<String, dynamic>)> _statusListeners = [];
  final List<void Function(Map<String, dynamic>)> _messageListeners = [];

  void addStatusListener(void Function(Map<String, dynamic>) listener) {
    if (!_statusListeners.contains(listener)) {
      _statusListeners.add(listener);
    }
  }

  void removeStatusListener(void Function(Map<String, dynamic>) listener) {
    _statusListeners.remove(listener);
  }

  void addMessageListener(void Function(Map<String, dynamic>) listener) {
    if (!_messageListeners.contains(listener)) {
      _messageListeners.add(listener);
    }
  }

  void removeMessageListener(void Function(Map<String, dynamic>) listener) {
    _messageListeners.remove(listener);
  }

  Future<void> connect(int userId) async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null || token.isEmpty) return;

    socket?.dispose();

    socket = IO.io(
      BASE_URL,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableForceNew()
          .enableReconnection()
          .setQuery({'userId': userId.toString()})
          .setAuthFn((callback) {
            final current = FirebaseAuth.instance.currentUser;
            if (current == null) {
              callback({});
              return;
            }
            current.getIdToken().then(
              (t) => callback({'token': t ?? ''}),
              onError: (_) => callback({'token': ''}),
            );
          })
          .build(),
    );

    socket!.onConnect((_) {
      print("✅ SOCKET CONNECTED");
      print("SOCKET ID: ${socket?.id}");
    });

    socket!.on("user_status", (data) {
      if (data is Map) {
        final payload = Map<String, dynamic>.from(data);
        for (final listener in List.of(_statusListeners)) {
          listener(payload);
        }
      }
    });

    socket!.on("new_message_notification", (data) {
      if (data is Map) {
        final payload = Map<String, dynamic>.from(data);
        for (final listener in List.of(_messageListeners)) {
          listener(payload);
        }
      }
    });

    socket!.onDisconnect((_) {
      print("❌ SOCKET DISCONNECTED");
    });

    socket!.onConnectError((data) {
      print("❌ CONNECT ERROR: $data");
    });

    socket!.onError((data) {
      print("❌ SOCKET ERROR: $data");
    });

    socket!.connect();
  }

  void disconnect() {
    socket?.disconnect();
    socket?.dispose();
    socket = null;
  }
}