import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import '../widgets/empty_cart_view.dart';
import '../providers/cart_provider.dart';
import 'checkout _page.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authProvider);
    final isLoggedIn = authAsync.maybeWhen(
      data: (user) => user != null,
      orElse: () => false,
    );

    final cartItems = ref.watch(cartProvider);
    final double totalAmount = cartItems.fold(
      0, (sum, item) => sum + (item.price * item.quantity),
    );

    const Color farmGreen = Color(0xFF176B3A);

    if (!isLoggedIn) {
      return const Scaffold(
        body: EmptyCartView(),
      );
    }

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F1),
      appBar: AppBar(
        title: Text(
          l10n.myCart,
          style: GoogleFonts.plusJakartaSans(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1B1B1B),
          ),
        ),
        leading: null,
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              onPressed: () => _showClearCartDialog(context, ref),
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
            )
        ],
      ),
      body: cartItems.isEmpty
          ? _buildInternalEmptyState(context)
          : RefreshIndicator(
              onRefresh: () async {
                // Refresh cart data
                ref.invalidate(cartProvider);
                await Future.delayed(const Duration(milliseconds: 500));
              },
              color: Colors.green.shade700,
              backgroundColor: Colors.white,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return _buildCartItem(item, ref, farmGreen);
                },
              ),
            ),
      // SafeArea ensures the button stays above phone nav buttons
      bottomNavigationBar: cartItems.isEmpty
          ? null
          : SafeArea(
              child: _buildStickyCheckoutSection(context, totalAmount, farmGreen),
            ),
    );
  }

  Widget _buildStickyCheckoutSection(BuildContext context, double total, Color farmGreen) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        border: const Border(top: BorderSide(color: Color(0xFFE2EBE3), width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.totalAmount,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                "${total.toStringAsFixed(2)} ETB",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: farmGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: ElevatedButton(
              onPressed: () {
                // Navigate to the Checkout Page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CheckoutScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: farmGreen,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: Text(
                l10n.proceedToCheckout,
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInternalEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_basket_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            l10n.emptyCart,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Time to add some fresh items!",
            style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade400, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(dynamic item, WidgetRef ref, Color accentColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2EBE3), width: 1),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: ImageHelper.buildNetworkImage(
              imageUrl: item.image,
              height: 75,
              width: 75,
              fit: BoxFit.cover,
              cacheWidth: 150,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => ref.read(cartProvider.notifier).removeFromCart(item.id),
                      child: const Icon(Icons.close_rounded, color: Colors.grey, size: 18),
                    ),
                  ],
                ),
                Text(
                  "${item.price} ETB / ${item.unit}",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        "${(item.price * item.quantity).toStringAsFixed(2)} ETB",
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w900,
                          color: accentColor,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          _qtyAction(Icons.remove, () {
                            if (item.quantity > 1) {
                              ref.read(cartProvider.notifier).updateQuantity(item.id, item.quantity - 1);
                            }
                          }, accentColor),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              "${item.quantity}",
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          _qtyAction(Icons.add, () {
                            ref.read(cartProvider.notifier).updateQuantity(item.id, item.quantity + 1);
                          }, accentColor),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyAction(IconData icon, VoidCallback onTap, Color color) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Icon(icon, size: 14, color: color),
      ),
    );
  }

  void _showClearCartDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.clearCart),
        content: Text(l10n.clearListConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clearCart();
              Navigator.pop(context);
            },
            child: Text(l10n.clearAll, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

