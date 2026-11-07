import 'package:ecommerce_app_1/core/utils/image_helper.dart';

class ChatMessage {
  final String id;
  final String roomId;
  final String senderId;
  final String? senderFirstname;
  final String? senderLastname;
  final String? senderRole;
  final String messageText;
  final String messageType;
  final String? productId;
  final String? productTitle;
  final String? productImage;
  final double? productPrice;
  final String? mediaUrl;
  final bool isRead;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderId,
    this.senderFirstname,
    this.senderLastname,
    this.senderRole,
    required this.messageText,
    this.messageType = 'text',
    this.productId,
    this.productTitle,
    this.productImage,
    this.productPrice,
    this.mediaUrl,
    this.isRead = false,
    required this.createdAt,
  });

  bool isMe(String currentUserId) => senderId == currentUserId;

  ChatMessage copyWith({
    String? id,
    String? roomId,
    String? senderId,
    String? senderFirstname,
    String? senderLastname,
    String? senderRole,
    String? messageText,
    String? messageType,
    String? productId,
    String? productTitle,
    String? productImage,
    double? productPrice,
    String? mediaUrl,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      senderId: senderId ?? this.senderId,
      senderFirstname: senderFirstname ?? this.senderFirstname,
      senderLastname: senderLastname ?? this.senderLastname,
      senderRole: senderRole ?? this.senderRole,
      messageText: messageText ?? this.messageText,
      messageType: messageType ?? this.messageType,
      productId: productId ?? this.productId,
      productTitle: productTitle ?? this.productTitle,
      productImage: productImage ?? this.productImage,
      productPrice: productPrice ?? this.productPrice,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate = DateTime.now();
    if (json['createdAt'] != null || json['created_at'] != null) {
      try {
        parsedDate = DateTime.parse(
          (json['createdAt'] ?? json['created_at']).toString(),
        );
      } catch (_) {}
    }

    return ChatMessage(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      roomId: (json['threadId'] ?? json['thread_id'] ?? json['roomId'] ?? json['room_id'])?.toString() ?? '',
      senderId: (json['senderId'] ?? json['sender_id'])?.toString() ?? '',
      senderFirstname: (json['senderFirstname'] ?? json['sender_firstname'])?.toString(),
      senderLastname: (json['senderLastname'] ?? json['sender_lastname'])?.toString(),
      senderRole: (json['senderRole'] ?? json['sender_role'])?.toString(),
      messageText: (json['messageText'] ?? json['message_text'])?.toString() ?? '',
      messageType: (json['messageType'] ?? json['message_type'])?.toString() ?? 'text',
      productId: (json['productId'] ?? json['product_id'])?.toString(),
      productTitle: (json['productTitle'] ?? json['product_title'])?.toString(),
      productImage: ImageHelper.extractImageUrl(json['productImage'] ?? json['product_image']),
      productPrice: _parseDouble(json['productPrice'] ?? json['product_price']),
      mediaUrl: (json['mediaUrl'] ?? json['media_url'])?.toString(),
      isRead: json['isRead'] == true || json['is_read'] == true,
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'roomId': roomId,
        'senderId': senderId,
        'senderRole': senderRole,
        'messageText': messageText,
        'messageType': messageType,
        'productId': productId,
        'productTitle': productTitle,
        'productImage': productImage,
        'productPrice': productPrice,
        'mediaUrl': mediaUrl,
        'isRead': isRead,
        'createdAt': createdAt.toIso8601String(),
      };
}

double? _parseDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
