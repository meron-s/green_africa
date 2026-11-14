import 'api_endpoints.dart';

class NewChatEndpoints {
  NewChatEndpoints._();

  static String get base => ApiEndpoints.base;

  // Start or get chat thread for a product
  static String get startThread => '${base}api/chat/thread/start';

  // Get messages in a thread
  static String threadMessages(String threadId) => '${base}api/chat/thread/$threadId/messages';

  // Send message in thread
  static String sendMessage(String threadId) => '${base}api/chat/thread/$threadId/message';

  // Mark thread messages as read
  static String markThreadRead(String threadId) => '${base}api/chat/thread/$threadId/read';

  // Get my chat list (merchants/customers)
  static String get myChats => '${base}api/chat/my-chats?as=customer';
  static String myChatsForRole(String role) => '${base}api/chat/my-chats?as=$role';

  // Get product threads with specific user
  static String productThreads(String otherUserId) =>
      '${base}api/chat/products/$otherUserId?as=customer';
  static String productThreadsForRole(String otherUserId, String role) =>
      '${base}api/chat/products/$otherUserId?as=$role';

  // Get unread count
  static String get unreadCount => '${base}api/chat/unread-count';
}
