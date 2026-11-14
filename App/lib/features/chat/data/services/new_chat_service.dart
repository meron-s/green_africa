import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecommerce_app_1/core/constants/new_api_endpoints.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_thread_model.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_message_model.dart';

class NewChatService {
  Future<Map<String, String>> _getHeaders() async {
    final token = await TokenService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Start or get chat thread for a product
  Future<ChatThread?> startProductChat({
    required String productId,
    required String merchantId,
  }) async {
    try {
      final headers = await _getHeaders();
      print('🚀 Starting product chat: product=$productId, merchant=$merchantId');
      
      final response = await http.post(
        Uri.parse(NewChatEndpoints.startThread),
        headers: headers,
        body: jsonEncode({
          'productId': productId,
          'merchantId': merchantId,
        }),
      );

      print('🚀 Start chat response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Thread created/found: ${data['thread']?['id']}');
        return ChatThread.fromJson(data['thread'] as Map<String, dynamic>);
      } else {
        print('❌ Failed to start chat: ${response.statusCode} - ${response.body}');
        throw Exception(response.body);
      }
    } catch (e) {
      print('❌ Error starting chat: $e');
      rethrow;
    }
  }

  // Get messages in a thread
  Future<List<ChatMessage>> getThreadMessages(String threadId) async {
    try {
      final headers = await _getHeaders();
      print('📥 Getting messages for thread: $threadId');
      
      final response = await http.get(
        Uri.parse(NewChatEndpoints.threadMessages(threadId)),
        headers: headers,
      );

      print('📥 Messages response: ${response.statusCode}');
      print('📥 Response body length: ${response.body.length}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('📥 Decoded data keys: ${data.keys}');
        final List<dynamic> messagesJson = data['messages'] ?? [];
        print('📥 Got ${messagesJson.length} messages');
        if (messagesJson.isNotEmpty) {
          print('📥 First message sample: ${messagesJson[0]}');
        }
        
        final messages = messagesJson
            .map((json) {
              try {
                return ChatMessage.fromJson(json as Map<String, dynamic>);
              } catch (e) {
                print('❌ Error parsing message: $e');
                print('❌ Message JSON: $json');
                return null;
              }
            })
            .where((m) => m != null)
            .cast<ChatMessage>()
            .toList();
        
        print('✅ Returning ${messages.length} parsed messages');
        return messages;
      } else {
        print('❌ Failed to get messages: ${response.statusCode} - ${response.body}');
        throw Exception('Failed to get messages: ${response.statusCode}');
      }
    } catch (e, stack) {
      print('❌ Error getting messages: $e');
      print('❌ Stack trace: $stack');
      rethrow;
    }
  }

  // Mark all incoming messages in a thread as read via REST
  Future<bool> markThreadAsRead(String threadId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.put(
        Uri.parse(NewChatEndpoints.markThreadRead(threadId)),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      print('❌ Error marking thread read via REST: $e');
      return false;
    }
  }

  // Send message in thread
  Future<ChatMessage?> sendMessage({
    required String threadId,
    required String messageText,
    String? messageType,
    String? mediaUrl,
  }) async {
    try {
      final headers = await _getHeaders();
      print('📤 Sending message to thread: $threadId');
      
      final response = await http.post(
        Uri.parse(NewChatEndpoints.sendMessage(threadId)),
        headers: headers,
        body: jsonEncode({
          'messageText': messageText,
          if (messageType != null) 'messageType': messageType,
          if (mediaUrl != null) 'mediaUrl': mediaUrl,
        }),
      );

      print('📤 Send response: ${response.statusCode}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Message sent: ${data['message']?['id']}');
        return ChatMessage.fromJson(data['message'] as Map<String, dynamic>);
      } else {
        print('❌ Failed to send: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ Error sending: $e');
    }
    return null;
  }

  // Get my chat list (grouped by merchant/customer)
  Future<List<ChatContact>> getMyChatList({String? asRole}) async {
    try {
      final headers = await _getHeaders();
      final role = asRole ?? (await TokenService.getUserRole()) ?? 'customer';
      final roleQuery = role == 'merchant' ? 'merchant' : 'customer';
      print('📋 Getting my chat list as $roleQuery');
      
      final response = await http.get(
        Uri.parse(NewChatEndpoints.myChatsForRole(roleQuery)),
        headers: headers,
      );

      print('📋 Chat list response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> chatsJson = data['chats'] ?? [];
        print('📋 Found ${chatsJson.length} contacts');
        return chatsJson
            .map((json) => ChatContact.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        print('❌ Failed to get list: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error getting list: $e');
    }
    return [];
  }

  // Get product threads with specific user
  Future<List<ChatThread>> getProductThreads(String otherUserId, {String? asRole}) async {
    try {
      final headers = await _getHeaders();
      final role = asRole ?? (await TokenService.getUserRole()) ?? 'customer';
      final roleQuery = role == 'merchant' ? 'merchant' : 'customer';
      print('📦 Getting product threads with: $otherUserId as $roleQuery');
      
      final response = await http.get(
        Uri.parse(NewChatEndpoints.productThreadsForRole(otherUserId, roleQuery)),
        headers: headers,
      );

      print('📦 Product threads response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> threadsJson = data['threads'] ?? [];
        print('📦 Found ${threadsJson.length} product threads');
        return threadsJson
            .map((json) => ChatThread.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        print('❌ Failed to get threads: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error getting threads: $e');
    }
    return [];
  }

  // Get unread count
  Future<int> getUnreadCount() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(
        Uri.parse(NewChatEndpoints.unreadCount),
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
