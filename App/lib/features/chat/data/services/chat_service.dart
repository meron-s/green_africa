import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_room_model.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_message_model.dart';

class ChatService {
  Future<Map<String, String>> _getHeaders() async {
    final token = await TokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Get user's chat rooms
  Future<List<ChatRoom>> getUserRooms() async {
    try {
      final headers = await _getHeaders();
      final url = ApiEndpoints.chatRooms;
      print('📥 Fetching chat rooms from: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('📥 Chat rooms response status: ${response.statusCode}');
      print('📥 Chat rooms response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> roomsJson = data['rooms'] ?? [];
        print('📥 Found ${roomsJson.length} chat rooms');
        if (roomsJson.isNotEmpty) {
          print('📥 First room data: ${roomsJson[0]}');
        }
        return roomsJson.map((json) => ChatRoom.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        print('❌ Failed to fetch chat rooms: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error fetching chat rooms: $e');
    }
    return [];
  }

  // Start or get chat room with merchant
  Future<ChatRoom?> startChat({required String merchantId, String? productId}) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse(ApiEndpoints.chatStart),
        headers: headers,
        body: jsonEncode({
          'merchantId': merchantId,
          if (productId != null) 'productId': productId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data['room'] != null) {
          return ChatRoom.fromJson(data['room'] as Map<String, dynamic>);
        }
      }
    } catch (e) {
      print('Error starting chat: $e');
    }
    return null;
  }

  // Get messages for a specific room
  Future<List<ChatMessage>> getMessages(String roomId) async {
    try {
      final headers = await _getHeaders();
      final url = ApiEndpoints.chatMessages(roomId);
      print('📥 Fetching messages from: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('📥 Response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> messagesJson = data['messages'] ?? [];
        print('📥 Got ${messagesJson.length} messages from API');
        return messagesJson
            .map((json) => ChatMessage.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        print('❌ Failed to fetch messages: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error fetching messages: $e');
    }
    return [];
  }

  // Send a message
  Future<ChatMessage?> sendMessage({
    required String roomId,
    required String messageText,
    String? productId,
    String? messageType,
    String? mediaUrl,
  }) async {
    try {
      final headers = await _getHeaders();
      final body = {
        'roomId': roomId,
        'messageText': messageText,
        if (productId != null) 'productId': productId,
        if (messageType != null) 'messageType': messageType,
        if (mediaUrl != null) 'mediaUrl': mediaUrl,
      };
      
      print('📤 Sending message: $messageText to room: $roomId');
      
      final response = await http.post(
        Uri.parse(ApiEndpoints.chatSendMessage),
        headers: headers,
        body: jsonEncode(body),
      );

      print('📤 Send response: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        print('📤 Response data: $data');
        if (data['message'] != null) {
          final msg = ChatMessage.fromJson(data['message'] as Map<String, dynamic>);
          print('✅ Message sent successfully with ID: ${msg.id}');
          return msg;
        }
      } else {
        print('❌ Failed to send message: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error sending message: $e');
    }
    return null;
  }

  // Get unread count
  Future<int> getUnreadCount() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(ApiEndpoints.chatUnread),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return (data['unreadCount'] as num?)?.toInt() ?? 0;
      }
    } catch (e) {
      print('Error getting unread count: $e');
    }
    return 0;
  }
}
