import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../domain/models/cart_item_model.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

class CartNotifier extends Notifier<List<CartItem>> {
  static const String _cartKey = 'cart_items';

  @override
  List<CartItem> build() {
    _loadCartSync();
    return [];
  }

  void _loadCartSync() {
    Future.microtask(() async {
      final cart = await _loadCart();
      state = cart;
    });
  }

  Future<List<CartItem>> _loadCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(_cartKey);
      if (cartJson != null) {
        final List<dynamic> decoded = jsonDecode(cartJson);
        return decoded.map((item) => CartItem.fromJson(item as Map<String, dynamic>)).toList();
      }
    } catch (e) {
      print('Error loading cart: $e');
    }
    return [];
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = jsonEncode(state.map((item) => item.toJson()).toList());
      await prefs.setString(_cartKey, cartJson);
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  void addToCart(Product product, int quantity) {
    final index = state.indexWhere((item) => item.id == product.id);
    if (index != -1) {
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == index)
            state[i].copyWith(quantity: state[i].quantity + quantity)
          else
            state[i]
      ];
    } else {
      state = [
        ...state,
        CartItem(
          id: product.id,
          name: product.name,
          price: product.price,
          image: product.image,
          unit: product.effectiveUnit,
          quantity: quantity,
        ),
      ];
    }
    _saveCart();
  }

  void updateQuantity(String id, int newQuantity) {
    if (newQuantity <= 0) {
      removeFromCart(id);
      return;
    }
    final item = state.firstWhere((i) => i.id == id, orElse: () => throw Exception());

    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(quantity: newQuantity) else item
    ];
    _saveCart();
  }

  void removeFromCart(String id) {
    state = state.where((item) => item.id != id).toList();
    _saveCart();
  }

  void clearCart() {
    state = [];
    _saveCart();
  }

  double get totalCartPrice =>
      state.fold(0, (total, item) => total + (item.price * item.quantity));
}
