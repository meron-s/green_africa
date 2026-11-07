import 'package:ecommerce_app_1/core/utils/image_helper.dart';

class ChatThread {
  final String id;
  final String customerId;
  final String merchantId;
  final String productId;
  final String? productTitle;
  final List<dynamic>? productImages;
  final double? productPrice;
  final String? merchantFirstname;
  final String? merchantLastname;
  final String? customerFirstname;
  final String? customerLastname;
  final String? lastMessageText;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isActive;
  final bool isBlocked;

  ChatThread({
    required this.id,
    required this.customerId,
    required this.merchantId,
    required this.productId,
    this.productTitle,
    this.productImages,
    this.productPrice,
    this.merchantFirstname,
    this.merchantLastname,
    this.customerFirstname,
    this.customerLastname,
    this.lastMessageText,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isActive = true,
    this.isBlocked = false,
  });

  String get otherUserName {
    final first = merchantFirstname ?? '';
    final last = merchantLastname ?? '';
    final full = '$first $last'.trim();
    return full.isNotEmpty ? full : 'Merchant';
  }

  String? get primaryImageUrl => ImageHelper.extractImageUrl(productImages);

  factory ChatThread.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    if (json['lastMessageAt'] != null || json['last_message_at'] != null) {
      try {
        parsedDate = DateTime.parse(
          (json['lastMessageAt'] ?? json['last_message_at']).toString(),
        );
      } catch (_) {}
    }

    // Parse product price - handle both string and number
    double? parsedPrice;
    final priceValue = json['productPrice'] ?? json['product_price'];
    if (priceValue != null) {
      if (priceValue is num) {
        parsedPrice = priceValue.toDouble();
      } else if (priceValue is String) {
        parsedPrice = double.tryParse(priceValue);
      }
    }

    return ChatThread(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      customerId: (json['customerId'] ?? json['customer_id'])?.toString() ?? '',
      merchantId: (json['merchantId'] ?? json['merchant_id'])?.toString() ?? '',
      productId: (json['productId'] ?? json['product_id'])?.toString() ?? '',
      productTitle: (json['productTitle'] ?? json['product_title'])?.toString(),
      productImages: json['productImages'] ?? json['product_images'],
      productPrice: parsedPrice,
      merchantFirstname: (json['merchantFirstname'] ?? json['merchant_firstname'])?.toString(),
      merchantLastname: (json['merchantLastname'] ?? json['merchant_lastname'])?.toString(),
      customerFirstname: (json['customerFirstname'] ?? json['customer_firstname'])?.toString(),
      customerLastname: (json['customerLastname'] ?? json['customer_lastname'])?.toString(),
      lastMessageText: (json['lastMessageText'] ?? json['last_message_text'])?.toString(),
      lastMessageAt: parsedDate,
      unreadCount: _toInt(json['unreadCount'] ?? json['unread_count']),
      isActive: json['isActive'] != false && json['is_active'] != false,
      isBlocked: json['isBlocked'] == true || json['is_blocked'] == true,
    );
  }
}

class ChatContact {
  final String userId;
  final String firstname;
  final String lastname;
  final String? profilePicture;
  final int threadCount;
  final int unreadCount;
  final DateTime? lastMessageAt;
  final String? lastMessageText;

  ChatContact({
    required this.userId,
    required this.firstname,
    required this.lastname,
    this.profilePicture,
    required this.threadCount,
    required this.unreadCount,
    this.lastMessageAt,
    this.lastMessageText,
  });

  String get displayName {
    final full = '$firstname $lastname'.trim();
    return full.isNotEmpty ? full : 'User';
  }

  factory ChatContact.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    if (json['lastMessageAt'] != null || json['last_message_at'] != null) {
      try {
        parsedDate = DateTime.parse(
          (json['lastMessageAt'] ?? json['last_message_at']).toString(),
        );
      } catch (_) {}
    }

    return ChatContact(
      userId: (json['otherUserId'] ?? json['other_user_id'])?.toString() ?? '',
      firstname: (json['otherUserFirstname'] ?? json['other_user_firstname'])?.toString() ?? '',
      lastname: (json['otherUserLastname'] ?? json['other_user_lastname'])?.toString() ?? '',
      profilePicture: (json['otherUserPicture'] ?? json['other_user_picture'])?.toString(),
      threadCount: _toInt(json['threadCount'] ?? json['thread_count']),
      unreadCount: _toInt(json['unreadCount'] ?? json['unread_count']),
      lastMessageAt: parsedDate,
      lastMessageText: (json['lastMessageText'] ?? json['last_message_text'])?.toString(),
    );
  }
}

int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}
