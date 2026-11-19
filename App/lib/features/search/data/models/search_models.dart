import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';

class SearchSuggestion {
  final String type; // 'product', 'brand', 'category'
  final String? id;
  final String text;
  final String? category;
  final String? brand;
  final double? price;
  final String? image;

  const SearchSuggestion({
    required this.type,
    this.id,
    required this.text,
    this.category,
    this.brand,
    this.price,
    this.image,
  });

  factory SearchSuggestion.fromJson(Map<String, dynamic> json) {
    return SearchSuggestion(
      type: json['type']?.toString() ?? 'product',
      id: json['id']?.toString(),
      text: json['text']?.toString() ?? '',
      category: json['category']?.toString(),
      brand: json['brand']?.toString(),
      price: json['price'] != null ? (double.tryParse(json['price'].toString()) ?? 0.0) : null,
      image: json['image']?.toString(),
    );
  }
}

class SearchFilterOptions {
  final List<String> categories;
  final List<String> brands;
  final List<String> locations;
  final List<String> conditions;
  final double minPrice;
  final double maxPrice;

  const SearchFilterOptions({
    this.categories = const [],
    this.brands = const [],
    this.locations = const [],
    this.conditions = const [],
    this.minPrice = 0.0,
    this.maxPrice = 10000000.0,
  });

  factory SearchFilterOptions.fromJson(Map<String, dynamic> json) {
    return SearchFilterOptions(
      categories: (json['categories'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      brands: (json['brands'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      locations: (json['locations'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      conditions: (json['conditions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [
        'Brand New',
        'Brand New Sealed',
        'Used (Like New)',
        'Foreign Used (Clean)',
        'Refurbished'
      ],
      minPrice: (json['minPrice'] != null) ? (double.tryParse(json['minPrice'].toString()) ?? 0.0) : 0.0,
      maxPrice: (json['maxPrice'] != null) ? (double.tryParse(json['maxPrice'].toString()) ?? 10000000.0) : 10000000.0,
    );
  }
}

class SearchFilterState {
  final String? category;
  final String? subcategory;
  final double? minPrice;
  final double? maxPrice;
  final String? brand;
  final String? condition;
  final String? location;
  final bool? inStock;
  final String sort; // 'relevance', 'newest', 'price_asc', 'price_desc', 'discount'

  const SearchFilterState({
    this.category,
    this.subcategory,
    this.minPrice,
    this.maxPrice,
    this.brand,
    this.condition,
    this.location,
    this.inStock,
    this.sort = 'relevance',
  });

  SearchFilterState copyWith({
    String? category,
    bool clearCategory = false,
    String? subcategory,
    bool clearSubcategory = false,
    double? minPrice,
    bool clearMinPrice = false,
    double? maxPrice,
    bool clearMaxPrice = false,
    String? brand,
    bool clearBrand = false,
    String? condition,
    bool clearCondition = false,
    String? location,
    bool clearLocation = false,
    bool? inStock,
    bool clearInStock = false,
    String? sort,
  }) {
    return SearchFilterState(
      category: clearCategory ? null : (category ?? this.category),
      subcategory: clearSubcategory ? null : (subcategory ?? this.subcategory),
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxPrice: clearMaxPrice ? null : (maxPrice ?? this.maxPrice),
      brand: clearBrand ? null : (brand ?? this.brand),
      condition: clearCondition ? null : (condition ?? this.condition),
      location: clearLocation ? null : (location ?? this.location),
      inStock: clearInStock ? null : (inStock ?? this.inStock),
      sort: sort ?? this.sort,
    );
  }

  int get activeFilterCount {
    int count = 0;
    if (category != null && category!.isNotEmpty && category != 'All') count++;
    if (subcategory != null && subcategory!.isNotEmpty && subcategory != 'All') count++;
    if (minPrice != null && minPrice! > 0) count++;
    if (maxPrice != null && maxPrice! > 0) count++;
    if (brand != null && brand!.isNotEmpty) count++;
    if (condition != null && condition!.isNotEmpty) count++;
    if (location != null && location!.isNotEmpty) count++;
    if (inStock == true) count++;
    return count;
  }

  Map<String, dynamic> toQueryParams() {
    final Map<String, dynamic> params = {};
    if (category != null && category!.isNotEmpty && category != 'All') {
      params['category'] = category;
    }
    if (subcategory != null && subcategory!.isNotEmpty && subcategory != 'All') {
      params['subcategory'] = subcategory;
    }
    if (minPrice != null && minPrice! > 0) {
      params['minPrice'] = minPrice;
    }
    if (maxPrice != null && maxPrice! > 0) {
      params['maxPrice'] = maxPrice;
    }
    if (brand != null && brand!.isNotEmpty) {
      params['brand'] = brand;
    }
    if (condition != null && condition!.isNotEmpty) {
      params['condition'] = condition;
    }
    if (location != null && location!.isNotEmpty) {
      params['location'] = location;
    }
    if (inStock == true) {
      params['inStock'] = 'true';
    }
    if (sort.isNotEmpty) {
      params['sort'] = sort;
    }
    return params;
  }
}

class SearchResultPage {
  final List<Product> products;
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasMore;

  const SearchResultPage({
    required this.products,
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasMore,
  });

  factory SearchResultPage.empty() {
    return const SearchResultPage(
      products: [],
      total: 0,
      page: 1,
      limit: 20,
      totalPages: 0,
      hasMore: false,
    );
  }
}
