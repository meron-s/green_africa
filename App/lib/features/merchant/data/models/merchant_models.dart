import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';

class MerchantDashboardData {
  final int totalProducts;
  final double totalSales;
  final int totalOrders;
  final int storeCount;
  final Map<String, int> categoryDistribution;
  final List<ProductModel> recentProducts;

  MerchantDashboardData({
    required this.totalProducts,
    required this.totalSales,
    required this.totalOrders,
    required this.storeCount,
    required this.categoryDistribution,
    required this.recentProducts,
  });

  factory MerchantDashboardData.empty() {
    return MerchantDashboardData(
      totalProducts: 0,
      totalSales: 0.0,
      totalOrders: 0,
      storeCount: 0,
      categoryDistribution: {},
      recentProducts: [],
    );
  }
}

class MerchantStoreModel {
  final String id;
  final String storeId;
  final String storeName;
  final String ownerId;
  final String address;
  final DateTime? createdAt;

  MerchantStoreModel({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.ownerId,
    required this.address,
    this.createdAt,
  });

  factory MerchantStoreModel.fromJson(Map<String, dynamic> json) {
    return MerchantStoreModel(
      id: json['_id'] ?? json['id'] ?? '',
      storeId: json['store_id'] ?? json['storeId'] ?? '',
      storeName: json['store_name'] ?? json['storeName'] ?? json['name'] ?? 'Store',
      ownerId: json['owner_id'] ?? json['owner'] ?? '',
      address: json['address'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}

class MerchantOrderItemModel {
  final String productId;
  final String title;
  final int count;
  final double price;
  final String? image;
  final String? postedByUserId;

  MerchantOrderItemModel({
    required this.productId,
    required this.title,
    required this.count,
    required this.price,
    this.image,
    this.postedByUserId,
  });

  factory MerchantOrderItemModel.fromJson(Map<String, dynamic> json) {
    return MerchantOrderItemModel(
      productId: json['product']?['_id'] ?? json['product_id'] ?? json['_id'] ?? '',
      title: json['product']?['title'] ?? json['name'] ?? json['title'] ?? 'Product',
      count: (json['count'] ?? json['quantity'] ?? 1) as int,
      price: ((json['price'] ?? 0) as num).toDouble(),
      image: json['product']?['images'] != null && (json['product']['images'] as List).isNotEmpty
          ? json['product']['images'][0]['secure_url'] ?? json['product']['images'][0]['url']
          : null,
      postedByUserId: json['postedByUserId'] ?? json['postedBy'] ?? json['product']?['postedByUserId'],
    );
  }
}

class MerchantOrderModel {
  final String id;
  final String orderStatus;
  final double totalPrice;
  final double totalPriceAfterDiscount;
  final String firstName;
  final String lastName;
  final String email;
  final String phoneNumber;
  final String address;
  final String city;
  final String country;
  final String postalCode;
  final DateTime? createdAt;
  final List<MerchantOrderItemModel> items;

  MerchantOrderModel({
    required this.id,
    required this.orderStatus,
    required this.totalPrice,
    required this.totalPriceAfterDiscount,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.city,
    required this.country,
    required this.postalCode,
    this.createdAt,
    required this.items,
  });

  factory MerchantOrderModel.fromJson(Map<String, dynamic> json) {
    final cartList = json['cart'] as List? ?? json['products'] as List? ?? [];
    return MerchantOrderModel(
      id: json['_id'] ?? json['id'] ?? '',
      orderStatus: json['orderStatus'] ?? json['status'] ?? 'pending',
      totalPrice: ((json['totalPrice'] ?? 0) as num).toDouble(),
      totalPriceAfterDiscount: ((json['totalPriceAfterDiscount'] ?? json['totalPrice'] ?? 0) as num).toDouble(),
      firstName: json['first_name'] ?? json['user']?['firstname'] ?? '',
      lastName: json['last_name'] ?? json['user']?['lastname'] ?? '',
      email: json['email'] ?? json['user']?['email'] ?? '',
      phoneNumber: json['phone_number'] ?? json['user']?['mobile'] ?? '',
      address: json['address'] ?? '',
      city: json['city'] ?? '',
      country: json['country'] ?? '',
      postalCode: json['postalCode'] ?? '',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      items: cartList.map((e) => MerchantOrderItemModel.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

class MerchantPackageModel {
  final String id;
  final String name;
  final double price;
  final String duration;
  final List<String> features;

  MerchantPackageModel({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.features,
  });

  factory MerchantPackageModel.fromJson(Map<String, dynamic> json) {
    return MerchantPackageModel(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? json['title'] ?? 'Package Tier',
      price: ((json['amount'] ?? json['price'] ?? 0) as num).toDouble(),
      duration: json['duration'] ?? 'Monthly',
      features: (json['features'] as List?)?.map((e) => e.toString()).toList() ?? [
        'Unlimited Product Listings',
        'Direct Chat with Buyers',
        'Verified Farm / Merchant Badge',
        'Priority Search Results',
      ],
    );
  }
}

class MerchantReportModel {
  final String id;
  final String title;
  final String description;
  final String issueType;
  final String priority;
  final String status;
  final DateTime? createdAt;

  MerchantReportModel({
    required this.id,
    required this.title,
    required this.description,
    required this.issueType,
    required this.priority,
    required this.status,
    this.createdAt,
  });

  factory MerchantReportModel.fromJson(Map<String, dynamic> json) {
    return MerchantReportModel(
      id: json['_id'] ?? json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      issueType: json['issueType'] ?? 'Technical',
      priority: json['priority'] ?? 'Medium',
      status: json['status'] ?? 'Submitted',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}
