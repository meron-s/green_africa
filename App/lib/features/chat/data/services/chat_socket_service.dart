import 'dart:async';

import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_message_model.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class ChatSocketService {
  io.Socket? _socket;
  String? _token;
  String? _userId;

  final _messageController = StreamController<ChatMessage>.broadcast();
  final _readController = StreamController<Map<String, dynamic>>.broadcast();
  final _threadController = StreamController<Map<String, dynamic>>.broadcast();
  final _unreadController = StreamController<int>.broadcast();

  Stream<ChatMessage> get messages => _messageController.stream;
  Stream<Map<String, dynamic>> get reads => _readController.stream;
  Stream<Map<String, dynamic>> get threadUpdates => _threadController.stream;
  Stream<int> get unreadCounts => _unreadController.stream;

  Future<void> connect() async {
    final token = await TokenService.getToken();
    if (token == null || token.isEmpty) return;

    if (_socket != null && _token == token) {
      if (!_socket!.connected) {
        _socket!.connect();
      }
      return;
    }

    disconnect();
    _token = token;
    _userId = await TokenService.getUserId();

    final cleanUrl = ApiEndpoints.base.replaceAll(RegExp(r'/+$'), '');

    _socket = io.io(
      cleanUrl,
      io.OptionBuilder()
          .setTransports(['websocket', 'polling'])
          .enableReconnection()
          .setReconnectionAttempts(30)
          .setReconnectionDelay(1000)
          .setReconnectionDelayMax(5000)
          .disableAutoConnect()
          .setAuth({'token': token})
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );

    _socket!
      ..onConnect((_) {
        // Connected
      })
      ..on('new_message', (data) {
        final json = _toMap(data);
        if (json != null) {
          try {
            _messageController.add(ChatMessage.fromJson(json));
          } catch (_) {}
        }
      })
      ..on('messages_read', (data) {
        final json = _toMap(data);
        if (json != null) _readController.add(json);
      })
      ..on('thread_updated', (data) {
        final json = _toMap(data);
        if (json != null) _threadController.add(json);
      })
      ..on('unread_count_updated', (data) {
        if (data is num) {
          _unreadController.add(data.toInt());
          return;
        }
        final json = _toMap(data);
        dynamic unreadCount = json?['unreadCount'];
        if (unreadCount == null && json?['customerId']?.toString() == _userId) {
          unreadCount = json?['customerUnread'];
        }
        if (unreadCount == null && json?['merchantId']?.toString() == _userId) {
          unreadCount = json?['merchantUnread'];
        }
        if (unreadCount is num) _unreadController.add(unreadCount.toInt());
      })
      ..connect();
  }

  Future<void> joinThread(String threadId) async {
    await connect();
    _socket?.emit('join_thread', {'threadId': threadId});
  }

  void leaveThread(String threadId) {
    _socket?.emit('leave_thread', {'threadId': threadId});
  }

  void markThreadRead(String threadId) {
    _socket?.emit('mark_thread_read', {'threadId': threadId});
  }

  Future<ChatMessage?> sendThreadMessage({
    required String threadId,
    required String messageText,
    String messageType = 'text',
    String? mediaUrl,
  }) async {
    await connect();
    final socket = _socket;
    if (socket == null) return null;

    final completer = Completer<ChatMessage?>();

    socket.emitWithAck(
      'send_thread_message',
      {
        'threadId': threadId,
        'messageText': messageText,
        'messageType': messageType,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
      },
      ack: (data) {
        if (completer.isCompleted) return;
        final json = _toMap(data);
        if (json?['success'] == true && json?['message'] != null) {
          completer.complete(ChatMessage.fromJson(_toMap(json!['message'])!));
        } else {
          completer.complete(null);
        }
      },
    );

    return completer.future.timeout(
      const Duration(seconds: 3),
      onTimeout: () => null,
    );
  }

  void disconnect() {
    _socket?.dispose();
    _socket = null;
  }

  void dispose() {
    disconnect();
    _messageController.close();
    _readController.close();
    _threadController.close();
    _unreadController.close();
  }

  Map<String, dynamic>? _toMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return null;
  }
}
