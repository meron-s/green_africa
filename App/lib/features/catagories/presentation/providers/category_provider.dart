import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/utils/product_list_filters.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/features/catagories/data/services/category_api_service.dart';

enum ViewType { circle, rectangle }

// API Providers
final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) {
  return ref.read(categoryApiServiceProvider).fetchCategories();
});

final subcategoriesProvider = FutureProvider<List<SubcategoryModel>>((ref) {
  return ref.read(categoryApiServiceProvider).fetchSubcategories();
});

// UI State Providers
final selectedSidebarIndexProvider = NotifierProvider<_IntNotifier, int>(_IntNotifier.new);
final viewTypeProvider = NotifierProvider<_ViewTypeNotifier, ViewType>(_ViewTypeNotifier.new);
final activeFilterProvider = NotifierProvider<_StringNotifier, String>(_StringNotifier.new);
final selectedSubcategoryProvider =
    NotifierProvider<_NullableStringNotifier, String?>(_NullableStringNotifier.new);

class _IntNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void set(int v) => state = v;
}

class _ViewTypeNotifier extends Notifier<ViewType> {
  @override
  ViewType build() => ViewType.rectangle;
  void set(ViewType v) => state = v;
}

class _StringNotifier extends Notifier<String> {
  @override
  String build() => marketplaceProductSortDefault;
  void set(String v) => state = v;
}

class _NullableStringNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? v) => state = v;
}
