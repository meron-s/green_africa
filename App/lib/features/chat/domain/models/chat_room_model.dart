class ChatRoom {
  final String id;
  final String customerId;
  final String merchantId;
  final String? otherUserFirstname;
  final String? otherUserLastname;
  final String? otherUserId;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isBlocked;
  final bool isActive;
  final List<dynamic>? products;

  ChatRoom({
    required this.id,
    required this.customerId,
    required this.merchantId,
    this.otherUserFirstname,
    this.otherUserLastname,
    this.otherUserId,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isBlocked = false,
    this.isActive = true,
    this.products,
  });

  String get displayName {
    final first = otherUserFirstname ?? '';
    final last = otherUserLastname ?? '';
    final full = '$first $last'.trim();
    return full.isNotEmpty ? full : 'Merchant';
  }

  String get merchantName => displayName;

  factory ChatRoom.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    if (json['lastMessageAt'] != null || json['last_message_at'] != null) {
      try {
        parsedDate = DateTime.parse(
          (json['lastMessageAt'] ?? json['last_message_at']).toString(),
        );
      } catch (_) {}
    }

    return ChatRoom(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      customerId: (json['customerId'] ?? json['customer_id'])?.toString() ?? '',
      merchantId: (json['merchantId'] ?? json['merchant_id'])?.toString() ?? '',
      otherUserFirstname: (json['otherUserFirstname'] ?? json['other_user_firstname'])?.toString(),
      otherUserLastname: (json['otherUserLastname'] ?? json['other_user_lastname'])?.toString(),
      otherUserId: (json['otherUserId'] ?? json['other_user_id'])?.toString(),
      lastMessage: (json['lastMessage'] ?? json['last_message'])?.toString(),
      lastMessageAt: parsedDate,
      unreadCount: (json['unreadCount'] ?? json['unread_count'] as num?)?.toInt() ?? 0,
      isBlocked: json['isBlocked'] == true || json['is_blocked'] == true,
      isActive: json['isActive'] != false && json['is_active'] != false,
      products: json['products'] as List<dynamic>?,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'customerId': customerId,
        'merchantId': merchantId,
        'otherUserFirstname': otherUserFirstname,
        'otherUserLastname': otherUserLastname,
        'otherUserId': otherUserId,
        'lastMessage': lastMessage,
        'lastMessageAt': lastMessageAt?.toIso8601String(),
        'unreadCount': unreadCount,
        'isBlocked': isBlocked,
        'isActive': isActive,
      };
}
