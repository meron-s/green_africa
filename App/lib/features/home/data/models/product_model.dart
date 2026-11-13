import 'package:intl/intl.dart';

double? _parseDouble(dynamic value, {bool allowNull = false}) {
  if (value == null) return allowNull ? null : 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is num) return value.toDouble();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return allowNull ? null : 0.0;
    try {
      return double.parse(trimmed);
    } catch (_) {
      return allowNull ? null : 0.0;
    }
  }
  return allowNull ? null : 0.0;
}

DateTime? _parseDateTime(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String && value.trim().isNotEmpty) {
    return DateTime.tryParse(value.trim());
  }
  return null;
}

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? oldPrice;
  final String image;
  final List<String> galleryImages;
  final String category;
  final String subcategory;
  final String unit;
  final bool isAvailable;
  final double rating;
  final int stockCount;
  final String adminId;
  final String adminName;
  final String adminWhatsapp;
  final String adminTelegram;
  final String? rawStatus;
  final DateTime? createdAt;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.oldPrice,
    required this.image,
    this.galleryImages = const [],
    required this.category,
    this.subcategory = '',
    this.unit = 'kg',
    this.isAvailable = true,
    this.rating = 0.0,
    this.stockCount = 0,
    String? merchantId,
    this.adminId = '',
    this.adminName = '',
    this.adminWhatsapp = '',
    this.adminTelegram = '',
    this.rawStatus,
    this.createdAt,
  }) : _legacyMerchantId = merchantId;

  final String? _legacyMerchantId;
  String get merchantId => adminId.isNotEmpty ? adminId : (_legacyMerchantId ?? '');

  factory Product.fromJson(Map<String, dynamic> json) {
    String imageUrl = '';
    
    // Strategy 1: Direct image field
    if (json['image'] != null && json['image'].toString().isNotEmpty) {
      imageUrl = json['image'].toString();
    }
    
    // Strategy 2: images array - extract secure_url or url from image objects
    if (imageUrl.isEmpty) {
      final images = json['images'] as List<dynamic>?;
      if (images != null && images.isNotEmpty) {
        final firstImage = images.first;
        if (firstImage is Map) {
          imageUrl = firstImage['secure_url']?.toString() ?? firstImage['url']?.toString() ?? '';
        } else if (firstImage is String) {
          imageUrl = firstImage;
        }
      }
    }
    
    // Strategy 3: colors fallback for existing data
    if (imageUrl.isEmpty) {
      final colors = json['colors'] as List<dynamic>?;
      if (colors != null && colors.isNotEmpty) {
        final firstColor = colors.first;
        if (firstColor is Map) {
          final colorImages = firstColor['images'] as List<dynamic>?;
          if (colorImages != null && colorImages.isNotEmpty) {
            final firstColorImage = colorImages.first;
            if (firstColorImage is Map) {
              imageUrl = firstColorImage['secure_url']?.toString() ?? firstColorImage['url']?.toString() ?? '';
            }
          }
        }
      }
    }
    
    // Strategy 4: thumbnail / productImage fallback
    if (imageUrl.isEmpty) {
      imageUrl = json['thumbnail']?.toString() ?? json['productImage']?.toString() ?? '';
    }

    final List<String> parsedGallery = [];
    if (json['images'] is List) {
      for (final img in (json['images'] as List)) {
        if (img is Map) {
          final u = img['secure_url']?.toString() ?? img['url']?.toString() ?? '';
          if (u.isNotEmpty && !parsedGallery.contains(u)) parsedGallery.add(u);
        } else if (img is String && img.isNotEmpty && !parsedGallery.contains(img)) {
          parsedGallery.add(img);
        }
      }
    }
    if (imageUrl.isNotEmpty && !parsedGallery.contains(imageUrl)) {
      parsedGallery.insert(0, imageUrl);
    }

    return Product(
      id: (json['_id'] ?? json['id'])?.toString() ?? '',
      name: (json['title'] ?? json['name'])?.toString() ?? 'Unknown Product',
      description: json['description']?.toString() ?? '',
      price: _parseDouble(json['price'] ?? json['Price']) ?? 0.0,
      oldPrice: _parseDouble(
        json['oldPrice'] ?? json['old_price'],
        allowNull: true,
      ),
      image: imageUrl,
      galleryImages: parsedGallery,
      category: json['category']?.toString() ?? 'General',
      subcategory: json['subcategory']?.toString() ?? '',
      unit: json['unit']?.toString() ?? 'kg',
      isAvailable: (json['quantity'] as num? ?? json['stockCount'] as num? ?? 1) > 0,
      rating: _parseDouble(json['totalrating'] ?? json['rating']) ?? 0.0,
      stockCount: (json['quantity'] ?? json['stockCount'] as num?)?.toInt() ?? 0,
      adminId: ((json['postedByUserId'] ?? json['PostedByuserId'] ?? json['postedbyuserid'] ?? json['adminId'] ?? json['merchantId'] ?? json['postedBy'])?.toString().trim().isNotEmpty ?? false)
          ? (json['postedByUserId'] ?? json['PostedByuserId'] ?? json['postedbyuserid'] ?? json['adminId'] ?? json['merchantId'] ?? json['postedBy']).toString().trim()
          : '0ed7e4a4-7abe-457b-b840-69008542dae7',
      adminName: (json['admin'] is Map ? json['admin']['name'] : json['adminName'])?.toString() ?? '',
      adminWhatsapp: ((json['admin'] is Map ? json['admin']['whatsapp'] : (json['adminWhatsapp'] ?? json['whatsapp']))?.toString().trim().isNotEmpty ?? false)
          ? (json['admin'] is Map ? json['admin']['whatsapp'] : (json['adminWhatsapp'] ?? json['whatsapp'])).toString()
          : '0961647532',
      adminTelegram: ((json['admin'] is Map ? json['admin']['telegram'] : (json['adminTelegram'] ?? json['telegram']))?.toString().trim().isNotEmpty ?? false)
          ? (json['admin'] is Map ? json['admin']['telegram'] : (json['adminTelegram'] ?? json['telegram'])).toString()
          : '0961647532',
      rawStatus: json['status']?.toString(),
      createdAt: _parseDateTime(
        json['createdAt'] ?? json['created_at'] ?? json['updatedAt'] ?? json['updated_at'],
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'title': name,
        'description': description,
        'price': price,
        'oldPrice': oldPrice,
        'image': image,
        'category': category,
        'subcategory': subcategory,
        'unit': unit,
        'quantity': stockCount,
        'totalrating': rating,
        'postedByUserId': merchantId,
        'status': status,
      };

  String get title => name;
  List<String> get images => galleryImages.isNotEmpty ? galleryImages : (image.isNotEmpty ? [image] : []);
  String get status => rawStatus ?? (isAvailable ? 'active' : 'inactive');
  int get quantity => stockCount;

  String get formattedPrice =>
      NumberFormat.currency(symbol: '', decimalDigits: 0).format(price);

  String get priceWithUnit => '$formattedPrice ETB / $unit';

  String get formattedOldPrice => oldPrice != null
      ? NumberFormat.currency(symbol: '', decimalDigits: 0).format(oldPrice)
      : '';

  String get discountPercentage {
    if (oldPrice != null && oldPrice! > price) {
      return '${(((oldPrice! - price) / oldPrice!) * 100).round()}%';
    }
    return '';
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? oldPrice,
    String? image,
    List<String>? galleryImages,
    String? category,
    String? subcategory,
    String? unit,
    bool? isAvailable,
    double? rating,
    int? stockCount,
    String? merchantId,
    String? rawStatus,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      image: image ?? this.image,
      galleryImages: galleryImages ?? this.galleryImages,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      unit: unit ?? this.unit,
      isAvailable: isAvailable ?? this.isAvailable,
      rating: rating ?? this.rating,
      stockCount: stockCount ?? this.stockCount,
      merchantId: merchantId ?? this.merchantId,
      rawStatus: rawStatus ?? this.rawStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

typedef ProductModel = Product;
