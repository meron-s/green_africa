import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/core/utils/catalog_subcategory_filter.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/core/utils/product_list_filters.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/category_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/price_range_filter_provider.dart';
import 'package:ecommerce_app_1/features/home/data/home_repository.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/data/models/promotion_model.dart';
import 'package:ecommerce_app_1/features/home/data/models/blog_model.dart';

final bottomNavIndexProvider = NotifierProvider<_IntNotifier, int>(_IntNotifier.new);

class _IntNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void set(int v) => state = v;
}

final searchQueryProvider = NotifierProvider<_SearchQueryNotifier, String>(_SearchQueryNotifier.new);

class _SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

final selectedCategoryProvider = NotifierProvider<_SelectedCategoryNotifier, String>(_SelectedCategoryNotifier.new);

class _SelectedCategoryNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  void set(String v) => state = v;
}

final productsProvider = AsyncNotifierProvider<ProductsNotifier, List<Product>>(ProductsNotifier.new);

class ProductsNotifier extends AsyncNotifier<List<Product>> {
  @override
  Future<List<Product>> build() async {
    try {
      final products = await ref.read(homeRepositoryProvider).fetchProducts(forceRefresh: true);
      _prewarmProductImages(products);
      return products;
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }

  void _prewarmProductImages(List<Product> products) {
    if (products.isEmpty) return;
    Future.microtask(() {
      for (final p in products.take(16)) {
        if (p.image.isNotEmpty) {
          final opt = ImageHelper.optimizeUrl(p.image, width: 360, quality: 75);
          final targetUrl = opt.isNotEmpty ? opt : p.image;
          try {
            NetworkImage(targetUrl).resolve(ImageConfiguration.empty);
          } catch (_) {}
        }
      }
    });
  }

  Future<void> refresh() async {
    final fallback = state.value ?? [];
    state = await AsyncValue.guard(() async {
      try {
        final products = await ref.read(homeRepositoryProvider).fetchProducts(forceRefresh: true);
        _prewarmProductImages(products);
        return products;
      } catch (e) {
        print('Error refreshing products: $e');
        return fallback;
      }
    });
  }
}

final filteredProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider).value ?? [];
  final searchQuery = ref.watch(searchQueryProvider).trim().toLowerCase();
  final selectedCategory = ref.watch(selectedCategoryProvider).trim();
  final selectedSubcategory = ref.watch(selectedSubcategoryProvider);
  final priceRange = ref.watch(priceRangeFilterProvider);
  final categories = ref.watch(categoriesProvider).value ?? [];
  final matchedCategory =
      selectedCategory == 'All' || selectedCategory.isEmpty
          ? null
          : categoryByTitleOrId(
              selectedCategory,
              categories,
            );

  var list = products.where((product) {
    final matchesSearch = searchQuery.isEmpty ||
        product.name.toLowerCase().contains(searchQuery) ||
        product.description.toLowerCase().contains(searchQuery) ||
        product.category.toLowerCase().contains(searchQuery) ||
        product.subcategory.toLowerCase().contains(searchQuery);

    if (selectedCategory == 'All' || selectedCategory.isEmpty) {
      return matchesSearch;
    }

    final matchesCategory = matchedCategory != null
        ? productBelongsToCategory(
            product,
            matchedCategory,
            categories,
          )
        : product.category.trim().toLowerCase() ==
            selectedCategory.trim().toLowerCase();

    return matchesSearch && matchesCategory;
  }).toList();

  if (selectedCategory != 'All' &&
      selectedCategory.isNotEmpty &&
      selectedSubcategory != null &&
      selectedSubcategory.trim().isNotEmpty) {
    final target = selectedSubcategory.toLowerCase();
    list = list.where((p) {
      final s = p.subcategory.toLowerCase();
      if (s.isEmpty) return false;
      return s == target || s.contains(target) || target.contains(s);
    }).toList();
  }

  if (priceRange.isActive) {
    list = filterProductsByMarketplacePrice(list, priceRange);
  }

  return applyProductListFilter(list, marketplaceProductSortDefault);
});

final surprisePicksProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider).value ?? [];
  return products.where((p) => p.isAvailable && p.rating >= 4.0).take(10).toList();
});

final newArrivalsProductsProvider = Provider<List<Product>>((ref) {
  final products = ref.watch(productsProvider).value ?? [];
  return products.where((p) => p.isAvailable).take(10).toList();
});

final promotionsProvider = AsyncNotifierProvider<PromotionsNotifier, List<Promotion>>(PromotionsNotifier.new);

class PromotionsNotifier extends AsyncNotifier<List<Promotion>> {
  @override
  Future<List<Promotion>> build() async {
    try {
      return await ref.read(homeRepositoryProvider).fetchPromotions();
    } catch (_) {
      return [];
    }
  }

  Future<void> refresh() async {
    final fallback = state.value ?? [];
    state = await AsyncValue.guard(() async {
      try {
        return await ref.read(homeRepositoryProvider).fetchPromotions();
      } catch (_) {
        return fallback;
      }
    });
  }
}

final blogsProvider = AsyncNotifierProvider<BlogsNotifier, List<BlogModel>>(BlogsNotifier.new);

class BlogsNotifier extends AsyncNotifier<List<BlogModel>> {
  @override
  Future<List<BlogModel>> build() async {
    try {
      return await ref.read(homeRepositoryProvider).fetchBlogs(forceRefresh: true);
    } catch (e) {
      print('Error fetching blogs: $e');
      return [];
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      try {
        return await ref.read(homeRepositoryProvider).fetchBlogs(forceRefresh: true);
      } catch (e) {
        print('Error refreshing blogs: $e');
        return [];
      }
    });
  }
}

// Ad filtering providers
final homeAdsProvider = Provider<List<BlogModel>>((ref) {
  final blogs = ref.watch(blogsProvider).value ?? [];
  return blogs.where((blog) => 
    blog.category.toLowerCase().contains('home') ||
    blog.category.toLowerCase() == 'home section'
  ).toList();
});

final categoryAdsProvider = Provider<List<BlogModel>>((ref) {
  final blogs = ref.watch(blogsProvider).value ?? [];
  return blogs.where((blog) => 
    blog.category.toLowerCase().contains('category') ||
    blog.category.toLowerCase() == 'category section'
  ).toList();
});

final popupAdsProvider = Provider<List<BlogModel>>((ref) {
  final blogs = ref.watch(blogsProvider).value ?? [];
  return blogs.where((blog) => 
    blog.category.toLowerCase().contains('popup') ||
    blog.category.toLowerCase().contains('popout') ||
    blog.category.toLowerCase() == 'popup section'
  ).toList();
});

final categorySpecificAdsProvider = Provider.family<List<BlogModel>, String>((ref, subcategory) {
  final blogs = ref.watch(blogsProvider).value ?? [];
  return blogs.where((blog) => 
    blog.subcategory.toLowerCase() == subcategory.toLowerCase()
  ).toList();
});

final bestPicksAdsProvider = Provider<List<BlogModel>>((ref) {
  final blogs = ref.watch(blogsProvider).value ?? [];
  return blogs.where((blog) => 
    blog.category.toLowerCase().contains('best picks') ||
    blog.category.toLowerCase() == 'best picks section'
  ).toList();
});

final newArrivalsAdsProvider = Provider<List<BlogModel>>((ref) {
  final blogs = ref.watch(blogsProvider).value ?? [];
  return blogs.where((blog) => 
    blog.category.toLowerCase().contains('new') ||
    blog.category.toLowerCase() == 'new arrivals' ||
    blog.category.toLowerCase() == 'new section'
  ).toList();
});
