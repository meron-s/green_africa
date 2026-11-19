import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static String get base {
    String url = 'https://api-green-africa-farmi.diredawarashotel.com/';
    try {
      if (dotenv.isInitialized && dotenv.env['BASE_URL'] != null && dotenv.env['BASE_URL']!.isNotEmpty) {
        url = dotenv.env['BASE_URL']!;
      }
    } catch (_) {}
    url = url.trim();
    if (!kIsWeb && Platform.isAndroid && (url.contains('localhost') || url.contains('127.0.0.1'))) {
      url = url.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2');
    }
    if (url.endsWith('/api/')) {
      url = url.substring(0, url.length - 4);
    } else if (url.endsWith('/api')) {
      url = url.substring(0, url.length - 3);
    }
    return url.endsWith('/') ? url : '$url/';
  }

  static String get register => '${base}api/user/appRegister';
  static String get login => '${base}api/user/login';
  static String get googleLogin => '${base}api/user/google-login';
  static String get verifyEmail => '${base}api/user/verify-email';
  static String get forgotPassword => '${base}api/user/ForgotPassword';
  static String get verifyOtp => '${base}api/user/verify-otp';
  static String get resetPassword => '${base}api/user/reset-password';
  static String get requestPinChangeOtp => '${base}api/user/request-pin-change-otp';
  static String get changePin => '${base}api/user/change-pin';

  static String get products => '${base}api/product/';
  static String get recentProducts => '${base}api/product/recent/';
  static String product(String id) => '${base}api/product/$id/';
  static String get search => '${base}api/product/search';
  static String get searchSuggestions => '${base}api/product/search/suggestions';
  static String get searchFilters => '${base}api/product/search/filters';

  static String get categories => '${base}api/category';
  static String get subcategories => '${base}api/subcategory';

  static String get blogs => '${base}api/blog';
  static String get promotions => '${base}api/blog';

  static String get cart => '${base}api/cart';
  static String get cartAdd => '${base}api/cart/add';
  static String get cartIncrease => '${base}api/cart/increase';
  static String get cartDecrease => '${base}api/cart/decrease';
  static String get cartRemove => '${base}api/cart/remove';
  static String get cartClear => '${base}api/cart/clear';

  static String get wishlist => '${base}api/wishlist';
  static String get wishlistAdd => '${base}api/wishlist/add';
  static String wishlistRemove(String productId) => '${base}api/wishlist/remove/$productId';

  static String get paymentInitialize => '${base}api/payment/initialize';
  static String get paymentVerify => '${base}api/payment/verify';

  static String get myOrders => '${base}api/user/getmyorders';
  static String get saveAddress => '${base}api/user/save-address';
  static String get updatePassword => '${base}api/user/password';

  static String get chatRooms => '${base}api/chat/my-chats?as=customer';
  static String get chatRoomsMerchant => '${base}api/chat/my-chats?as=merchant';
  static String get chatStart => '${base}api/chat/thread/start';
  static String chatMessages(String roomId) => '${base}api/chat/thread/$roomId/messages';
  static String get chatSendMessage => '${base}api/chat/thread';
  static String get chatUnread => '${base}api/chat/unread-count';

  // Merchant Portal Endpoints
  static String merchantDashboard(String merchantId) => '${base}api/product/MerchantdashBoard/$merchantId';
  static String merchantRecentProducts(String merchantId) => '${base}api/product/recent/$merchantId';
  static String merchantProducts(String merchantId) => '${base}api/product/AllProduct/$merchantId';
  static String productStatus(String productId) => '${base}api/product/status/$productId';
  static String get rejectedProducts => '${base}api/product/Rejected';
  static String get notApprovedProducts => '${base}api/product/NotApproved';
  static String get allOrders => '${base}api/user/getallorders';
  static String orderDetail(String id) => '${base}api/user/getaOrder/$id';
  static String userStores(String userId) => '${base}api/store/storeList/$userId';
  static String get stores => '${base}api/store';
  static String store(String id) => '${base}api/store/$id';
  static String get uploadImage => '${base}api/upload/create';
  static String deleteUploadedImage(String id) => '${base}api/upload/delete-img/$id';
  static String get documents => '${base}api/document';
  static String get packages => '${base}api/package';
  static String get reports => '${base}api/report';
  static String report(String id) => '${base}api/report/$id';
  static String get enquiries => '${base}api/enquiry';
  static String enquiry(String id) => '${base}api/enquiry/$id';
}
