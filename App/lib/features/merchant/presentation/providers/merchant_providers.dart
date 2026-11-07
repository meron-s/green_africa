import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/network/dio_provider.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import '../../data/models/merchant_models.dart';
import '../../data/services/merchant_api_service.dart';

final merchantApiServiceProvider = Provider<MerchantApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return MerchantApiService(dio);
});

class MerchantNavNotifier extends Notifier<int> {
  @override
  int build() => 0;

  @override
  set state(int value) => super.state = value;

  @override
  int get state => super.state;
}

final merchantNavIndexProvider = NotifierProvider<MerchantNavNotifier, int>(MerchantNavNotifier.new);

final merchantDashboardProvider = FutureProvider.autoDispose<MerchantDashboardData>((ref) async {
  final api = ref.watch(merchantApiServiceProvider);
  final userId = await TokenService.getUserId();
  if (userId == null || userId.isEmpty) return MerchantDashboardData.empty();
  return api.getDashboardData(userId);
});

final merchantProductsProvider = FutureProvider.autoDispose<List<ProductModel>>((ref) async {
  final api = ref.watch(merchantApiServiceProvider);
  final userId = await TokenService.getUserId();
  if (userId == null || userId.isEmpty) return [];
  return api.getMerchantProducts(userId);
});

final merchantRejectedProductsProvider = FutureProvider.autoDispose<List<ProductModel>>((ref) async {
  final api = ref.watch(merchantApiServiceProvider);
  final userId = await TokenService.getUserId();
  if (userId == null || userId.isEmpty) return [];
  return api.getRejectedProducts(userId);
});

final merchantOrdersProvider = FutureProvider.autoDispose<List<MerchantOrderModel>>((ref) async {
  final api = ref.watch(merchantApiServiceProvider);
  final userId = await TokenService.getUserId();
  if (userId == null || userId.isEmpty) return [];
  return api.getMerchantOrders(userId);
});

final merchantStoresProvider = FutureProvider.autoDispose<List<MerchantStoreModel>>((ref) async {
  final api = ref.watch(merchantApiServiceProvider);
  final userId = await TokenService.getUserId();
  if (userId == null || userId.isEmpty) return [];
  return api.getStores(userId);
});

final merchantPackagesProvider = FutureProvider.autoDispose<List<MerchantPackageModel>>((ref) async {
  final api = ref.watch(merchantApiServiceProvider);
  return api.getPackages();
});

final merchantReportsProvider = FutureProvider.autoDispose<List<MerchantReportModel>>((ref) async {
  final api = ref.watch(merchantApiServiceProvider);
  return api.getReports();
});
