import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/saved/data/wishlist_api_service.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';

final savedProductsProvider = NotifierProvider<SavedProductsNotifier, List<Product>>(SavedProductsNotifier.new);

class SavedProductsNotifier extends Notifier<List<Product>> {
  static const String _wishlistKey = 'wishlist_items';
  bool _loadScheduled = false;

  @override
  List<Product> build() {
    if (!_loadScheduled) {
      _loadScheduled = true;
      Future.microtask(() async {
        final wishlist = await _loadWishlistLocal();
        if (!ref.mounted) return;
        state = wishlist;
      });
    }
    return [];
  }

  Future<List<Product>> _loadWishlistLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wishlistJson = prefs.getString(_wishlistKey);
      if (wishlistJson != null) {
        final List<dynamic> decoded = jsonDecode(wishlistJson);
        return decoded.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      print('Error loading wishlist: $e');
    }
    return [];
  }

  Future<void> _saveWishlistLocal(List<Product> wishlist) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wishlistJson = jsonEncode(wishlist.map((p) => p.toJson()).toList());
      await prefs.setString(_wishlistKey, wishlistJson);
    } catch (e) {
      print('Error saving wishlist: $e');
    }
  }

  void toggleWishlist(Product product) {
    final isExist = state.any((p) => p.id == product.id);

    state = isExist
        ? state.where((p) => p.id != product.id).toList()
        : [...state, product];

    // Save to local storage
    _saveWishlistLocal(state);

    // Sync with backend if logged in
    _syncWithBackend(product, isExist);
  }

  Future<void> _syncWithBackend(Product product, bool isExist) async {
    try {
      final hasToken = await TokenService.hasToken();
      if (hasToken) {
        if (isExist) {
          await ref.read(wishlistApiServiceProvider).removeFromWishlist(product.id);
        } else {
          await ref.read(wishlistApiServiceProvider).addToWishlist(product.id);
        }
      }
    } catch (e) {
      print('Error syncing wishlist: $e');
    }
  }

  void toggleFavorite(Product product) => toggleWishlist(product);

  bool isSaved(String productId) => state.any((p) => p.id == productId);

  void clearWishlist() {
    state = [];
    _saveWishlistLocal([]);
  }

  Future<void> refresh() async {
    final wishlist = await _loadWishlistLocal();
    state = wishlist;
  }
}
