import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import '../constants/api_endpoints.dart';

class SocketService {
  io.Socket? _socket;

  static const _events = [
    'salon:status_updated',
    'seat:updated',
    'barber:updated',
    'serial:created',
    'serial:updated',
    'serial:day_reset',
    'review:created',
    'review:updated',
  ];

  void connect({required String? token, required void Function(String event) onUpdate}) {
    disconnect();
    final builder = io.OptionBuilder()
        .setTransports(['websocket', 'polling'])
        .enableAutoConnect()
        .enableReconnection();
    if (token != null && token.isNotEmpty) {
      builder.setAuth({'token': token});
    }

    final socket = io.io(ApiEndpoints.socketUrl, builder.build());
    for (final event in _events) {
      socket.on(event, (_) => onUpdate(event));
    }
    socket.onConnectError((err) => debugPrint('Socket error: $err'));
    _socket = socket;
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }
}
