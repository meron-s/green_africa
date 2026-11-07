import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ecommerce_app_1/core/constants/api_endpoints.dart';
import 'package:ecommerce_app_1/core/utils/xfile_upload.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import '../models/merchant_models.dart';

class MerchantApiService {
  final Dio _dio;

  MerchantApiService(this._dio);

  Future<Options> _authOptions() async {
    final token = await TokenService.getToken();
    return Options(
      headers: {
        'Accept': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
  }

  /// Dashboard overview data
  Future<MerchantDashboardData> getDashboardData(String merchantId) async {
    try {
      final options = await _authOptions();

      // 1. Categories & product counts
      final dashRes = await _dio.get(ApiEndpoints.merchantDashboard(merchantId), options: options);
      Map<String, int> catMap = {};
      if (dashRes.data != null && dashRes.data is List) {
        for (var item in (dashRes.data as List)) {
          final cat = item['_id']?.toString() ?? 'Other';
          final count = (item['count'] as num?)?.toInt() ?? 0;
          catMap[cat] = count;
        }
      }

      // 2. Recent products
      final recentRes = await _dio.get(ApiEndpoints.merchantRecentProducts(merchantId), options: options);
      List<ProductModel> recents = [];
      if (recentRes.data != null) {
        final list = recentRes.data is List ? recentRes.data as List : recentRes.data['data'] as List? ?? [];
        recents = list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
      }

      // 3. All products of this merchant
      final productsRes = await _dio.get(ApiEndpoints.merchantProducts(merchantId), options: options);
      int totalProductsCount = 0;
      if (productsRes.data != null) {
        final list = productsRes.data is List ? productsRes.data as List : productsRes.data['data'] as List? ?? [];
        totalProductsCount = list.length;
      }

      // 4. Orders
      final ordersRes = await _dio.get(ApiEndpoints.allOrders, options: options);
      int merchantOrdersCount = 0;
      double merchantTotalSales = 0.0;
      if (ordersRes.data != null) {
        final ordersList = ordersRes.data is List
            ? ordersRes.data as List
            : (ordersRes.data['orders'] as List? ?? []);
        for (var order in ordersList) {
          final cartItems = order['cart'] as List? ?? order['products'] as List? ?? [];
          final bool hasMerchantItem = cartItems.any((item) =>
              item['postedByUserId'] == merchantId ||
              item['postedBy'] == merchantId ||
              item['product']?['postedByUserId'] == merchantId);
          if (hasMerchantItem) {
            merchantOrdersCount++;
            merchantTotalSales += ((order['totalPriceAfterDiscount'] ?? order['totalPrice'] ?? 0) as num).toDouble();
          }
        }
      }

      // 5. Stores count
      final storesRes = await _dio.get(ApiEndpoints.userStores(merchantId), options: options);
      int storeCount = 0;
      if (storesRes.data != null && storesRes.data is List) {
        storeCount = (storesRes.data as List).length;
      }

      return MerchantDashboardData(
        totalProducts: totalProductsCount,
        totalSales: merchantTotalSales,
        totalOrders: merchantOrdersCount,
        storeCount: storeCount,
        categoryDistribution: catMap,
        recentProducts: recents,
      );
    } on DioException catch (e) {
      print('Error fetching merchant dashboard: $e');
      return MerchantDashboardData.empty();
    } catch (e) {
      print('Unexpected error in merchant dashboard: $e');
      return MerchantDashboardData.empty();
    }
  }

  /// Get merchant products
  Future<List<ProductModel>> getMerchantProducts(String merchantId) async {
    try {
      final options = await _authOptions();
      final res = await _dio.get(ApiEndpoints.merchantProducts(merchantId), options: options);
      if (res.data == null) return [];
      final list = res.data is List ? res.data as List : res.data['data'] as List? ?? [];
      return list.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to load products';
    }
  }

  /// Get single product detail
  Future<ProductModel> getProductDetail(String id) async {
    try {
      final res = await _dio.get(ApiEndpoints.product(id));
      final data = res.data is Map<String, dynamic> ? res.data : (res.data['product'] ?? res.data);
      return ProductModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to load product details';
    }
  }

  /// Create product
  Future<ProductModel> createProduct(Map<String, dynamic> productData) async {
    try {
      final options = await _authOptions();
      final res = await _dio.post(ApiEndpoints.products, data: productData, options: options);
      final data = res.data is Map<String, dynamic> ? res.data : (res.data['product'] ?? res.data);
      return ProductModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to create product';
    }
  }

  /// Update product
  Future<ProductModel> updateProduct(String id, Map<String, dynamic> productData) async {
    try {
      final options = await _authOptions();
      final res = await _dio.put(ApiEndpoints.product(id), data: productData, options: options);
      final data = res.data is Map<String, dynamic> ? res.data : (res.data['product'] ?? res.data);
      return ProductModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to update product';
    }
  }

  /// Delete product
  Future<void> deleteProduct(String id, String userId) async {
    try {
      final options = await _authOptions();
      await _dio.delete(
        ApiEndpoints.product(id),
        data: {'userId': userId},
        options: options,
      );
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to delete product';
    }
  }

  /// Update product active status
  Future<void> updateProductStatus(String id, String status) async {
    try {
      final options = await _authOptions();
      await _dio.put(
        ApiEndpoints.productStatus(id),
        data: {'status': status},
        options: options,
      );
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to update status';
    }
  }

  /// Get rejected products
  Future<List<ProductModel>> getRejectedProducts(String merchantId) async {
    try {
      final options = await _authOptions();
      final res = await _dio.get(ApiEndpoints.rejectedProducts, options: options);
      if (res.data == null) return [];
      final list = res.data is List ? res.data as List : res.data['data'] as List? ?? [];
      final filtered = list.where((item) =>
          item['postedByUserId'] == merchantId ||
          item['postedBy'] == merchantId ||
          item['owner'] == merchantId).toList();
      return filtered.map((e) => ProductModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      print('Error loading rejected products: $e');
      return [];
    }
  }

  /// Get merchant orders
  Future<List<MerchantOrderModel>> getMerchantOrders(String merchantId) async {
    try {
      final options = await _authOptions();
      final res = await _dio.get(ApiEndpoints.allOrders, options: options);
      if (res.data == null) return [];
      final ordersList = res.data is List ? res.data as List : (res.data['orders'] as List? ?? []);
      
      final merchantOrders = <MerchantOrderModel>[];
      for (var json in ordersList) {
        final order = MerchantOrderModel.fromJson(json as Map<String, dynamic>);
        final hasMerchantItems = order.items.any((item) => item.postedByUserId == merchantId);
        if (hasMerchantItems) {
          merchantOrders.add(order);
        }
      }
      return merchantOrders;
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to load orders';
    }
  }

  /// Get single order detail
  Future<MerchantOrderModel> getOrderDetail(String orderId) async {
    try {
      final options = await _authOptions();
      final res = await _dio.get(ApiEndpoints.orderDetail(orderId), options: options);
      final data = res.data is Map<String, dynamic>
          ? (res.data['orders'] ?? res.data['order'] ?? res.data)
          : res.data;
      return MerchantOrderModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to load order details';
    }
  }

  /// Get user stores
  Future<List<MerchantStoreModel>> getStores(String userId) async {
    try {
      final options = await _authOptions();
      final res = await _dio.get(ApiEndpoints.userStores(userId), options: options);
      if (res.data == null) return [];
      final list = res.data as List;
      return list.map((e) => MerchantStoreModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      print('Error fetching stores: $e');
      return [];
    }
  }

  /// Create a store
  Future<MerchantStoreModel> createStore({
    required String storeName,
    required String address,
    required String ownerId,
  }) async {
    try {
      final options = await _authOptions();
      final res = await _dio.post(
        ApiEndpoints.stores,
        data: {
          'storeName': storeName,
          'address': address,
          'owner_id': ownerId,
        },
        options: options,
      );
      final data = res.data['store'] ?? res.data;
      return MerchantStoreModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to create store';
    }
  }

  /// Multi-image upload to backend
  Future<List<Map<String, dynamic>>> uploadImages(List<XFile> images) async {
    try {
      final options = await _authOptions();
      final formData = FormData();
      for (final img in images) {
        formData.files.add(MapEntry(
          'multiple_image',
          await multipartFileFromXFile(img),
        ));
      }

      final res = await _dio.post(
        ApiEndpoints.uploadImage,
        data: formData,
        options: options,
      );

      if (res.data is List) {
        return (res.data as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to upload images';
    }
  }

  /// Submit document verification
  Future<void> submitVerificationDocument({
    required String tinNumber,
    required List<Map<String, dynamic>> images,
    required List<Map<String, dynamic>> idCardImages,
    required String userId,
  }) async {
    try {
      final options = await _authOptions();
      await _dio.post(
        ApiEndpoints.documents,
        data: {
          'TinNumber': tinNumber,
          'images': images,
          'idCardImages': idCardImages,
          'PostedByuserId': userId,
        },
        options: options,
      );
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to submit documents';
    }
  }

  /// Get membership packages
  Future<List<MerchantPackageModel>> getPackages() async {
    try {
      final options = await _authOptions();
      final res = await _dio.get(ApiEndpoints.packages, options: options);
      if (res.data == null) return [];
      final list = res.data is List ? res.data as List : (res.data['packages'] as List? ?? []);
      return list.map((e) => MerchantPackageModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      print('Error fetching packages: $e');
      return [];
    }
  }

  /// Submit issue report
  Future<void> submitReport({
    required String title,
    required String description,
    required String issueType,
    required String priority,
  }) async {
    try {
      final options = await _authOptions();
      await _dio.post(
        ApiEndpoints.reports,
        data: {
          'title': title,
          'description': description,
          'issueType': issueType,
          'priority': priority,
        },
        options: options,
      );
    } on DioException catch (e) {
      throw e.response?.data?['message'] ?? e.message ?? 'Failed to submit report';
    }
  }

  /// Get submitted reports
  Future<List<MerchantReportModel>> getReports() async {
    try {
      final options = await _authOptions();
      final res = await _dio.get(ApiEndpoints.reports, options: options);
      if (res.data == null) return [];
      final list = res.data is List ? res.data as List : (res.data['reports'] as List? ?? []);
      return list.map((e) => MerchantReportModel.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      print('Error loading reports: $e');
      return [];
    }
  }
}
