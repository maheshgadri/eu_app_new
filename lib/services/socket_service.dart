import 'package:socket_io_client/socket_io_client.dart' as IO;

import '../common/constants.dart';

class SocketService {
  static final SocketService _instance =
  SocketService._internal();

  factory SocketService() => _instance;

  SocketService._internal();

  late IO.Socket socket;

  void connect(int userId) {

    socket = IO.io(
      BASE_URL,

      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableForceNew()
          .enableReconnection()
          .setQuery({
        "userId": userId.toString(),
      })
          .build(),
    );

    socket.connect();

    socket.onConnect((_) {
      print("✅ SOCKET CONNECTED");
      print("SOCKET ID: ${socket.id}");
    });

    socket.onDisconnect((_) {
      print("❌ SOCKET DISCONNECTED");
    });

    socket.onConnectError((data) {
      print("❌ CONNECT ERROR: $data");
    });

    socket.onError((data) {
      print("❌ SOCKET ERROR: $data");
    });
  }

  void disconnect() {
    socket.disconnect();
  }
}