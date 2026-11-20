import 'dart:convert';
import 'package:intl/intl.dart';

enum ProductCategoryType {
  vehicle,
  property,
  phone,
  electronics,
  furniture,
  fruit,
  general,
}

ProductCategoryType resolveCategoryType(String category) {
  final c = category.toLowerCase();
  if (c.contains('vehicle') || c.contains('car') || c.contains('motorcycle') || c.contains('truck')) {
    return ProductCategoryType.vehicle;
  }
  if (c.contains('property') || c.contains('house') || c.contains('apartment') || c.contains('land') || c.contains('condo')) {
    return ProductCategoryType.property;
  }
  if (c.contains('phone') || c.contains('tablet') || c.contains('mobile') || c.contains('ipad')) {
    return ProductCategoryType.phone;
  }
  if (c.contains('electronic') || c.contains('laptop') || c.contains('camera') || c.contains('tv') || c.contains('console') || c.contains('drone')) {
    return ProductCategoryType.electronics;
  }
  if (c.contains('furniture') || c.contains('home') || c.contains('appliance') || c.contains('sofa') || c.contains('bed') || c.contains('mattress')) {
    return ProductCategoryType.furniture;
  }
  if (c.contains('fruit') || c.contains('vegetable') || c.contains('agri') || c.contains('produce') || c.contains('harvest') || c.contains('berry') || c.contains('citrus') || c.contains('banana') || c.contains('apple')) {
    return ProductCategoryType.fruit;
  }
  return ProductCategoryType.general;
}

String defaultUnitForCategory(String category) {
  switch (resolveCategoryType(category)) {
    case ProductCategoryType.vehicle:
      return 'vehicle';
    case ProductCategoryType.property:
      return 'property';
    case ProductCategoryType.phone:
    case ProductCategoryType.electronics:
      return 'item';
    case ProductCategoryType.furniture:
      return 'item';
    case ProductCategoryType.fruit:
      return 'kg';
    default:
      return 'item';
  }
}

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
  final Map<String, dynamic> attributes;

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
    this.unit = '',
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
    this.attributes = const {},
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

    Map<String, dynamic> parsedAttributes = {};
    if (json['attributes'] is Map) {
      parsedAttributes = Map<String, dynamic>.from(json['attributes']);
    } else if (json['attributes'] is String && json['attributes'].toString().trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(json['attributes'].toString());
        if (decoded is Map) {
          parsedAttributes = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {}
    }

    const specKeys = [
      'brand', 'model', 'year', 'mileage', 'fuelType', 'transmission', 'engine', 'condition', 'location',
      'propertyType', 'area', 'bedrooms', 'bathrooms', 'features', 'ownership', 'legalDetails',
      'storage', 'ram', 'batteryHealth', 'warranty', 'techSpecs', 'specs', 'specifications', 'type', 'material', 'dimensions',
      'freshness', 'harvestDate', 'origin', 'packaging', 'weight', 'storageInstructions'
    ];
    for (final k in specKeys) {
      if (parsedAttributes[k] == null && json[k] != null && json[k].toString().trim().isNotEmpty) {
        parsedAttributes[k] = json[k];
      }
    }

    // Bidirectional alias synchronization
    if (parsedAttributes['techSpecs'] != null && parsedAttributes['specs'] == null) {
      parsedAttributes['specs'] = parsedAttributes['techSpecs'];
      parsedAttributes['specifications'] = parsedAttributes['techSpecs'];
    } else if (parsedAttributes['specs'] != null && parsedAttributes['techSpecs'] == null) {
      parsedAttributes['techSpecs'] = parsedAttributes['specs'];
      parsedAttributes['specifications'] = parsedAttributes['specs'];
    }
    if (parsedAttributes['legalDetails'] != null && parsedAttributes['ownership'] == null) {
      parsedAttributes['ownership'] = parsedAttributes['legalDetails'];
    } else if (parsedAttributes['ownership'] != null && parsedAttributes['legalDetails'] == null) {
      parsedAttributes['legalDetails'] = parsedAttributes['ownership'];
    }
    if (parsedAttributes['brand'] == null && json['brand'] != null && json['brand'].toString().trim().isNotEmpty) {
      parsedAttributes['brand'] = json['brand'].toString().trim();
    }

    final cat = (json['category'] ?? 'General').toString();
    final rawUnit = json['unit']?.toString().trim() ?? '';
    final resolvedUnit = rawUnit.isNotEmpty
        ? rawUnit
        : (parsedAttributes['unit']?.toString().trim().isNotEmpty == true
            ? parsedAttributes['unit'].toString().trim()
            : defaultUnitForCategory(cat));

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
      category: cat,
      subcategory: json['subcategory']?.toString() ?? '',
      unit: resolvedUnit,
      attributes: parsedAttributes,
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
        'unit': effectiveUnit,
        'quantity': stockCount,
        'totalrating': rating,
        'postedByUserId': merchantId,
        'status': status,
        'attributes': attributes,
      };

  String get title => name;
  String get brand => attributes['brand']?.toString().trim() ?? '';
  String get effectiveBrand => attributes['brand']?.toString().trim() ?? '';
  List<String> get images => galleryImages.isNotEmpty ? galleryImages : (image.isNotEmpty ? [image] : []);
  String get status => rawStatus ?? (isAvailable ? 'active' : 'inactive');
  int get quantity => stockCount;

  ProductCategoryType get categoryType => resolveCategoryType(category);

  String get effectiveUnit {
    if (unit.trim().isNotEmpty && unit.trim().toLowerCase() != 'kg') {
      return unit.trim();
    }
    if (categoryType != ProductCategoryType.fruit) {
      return defaultUnitForCategory(category);
    }
    return unit.trim().isNotEmpty ? unit.trim() : 'kg';
  }

  String get formattedPrice =>
      NumberFormat.currency(symbol: '', decimalDigits: 0).format(price);

  String get priceWithUnit => '$formattedPrice ETB / $effectiveUnit';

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
    Map<String, dynamic>? attributes,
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
      attributes: attributes ?? this.attributes,
    );
  }
}

typedef ProductModel = Product;
