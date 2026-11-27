import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:ecommerce_app_1/features/cart/presentation/providers/cart_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_detail.dart';

class CategoryProductCard extends ConsumerWidget {
  final Product product;

  const CategoryProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(savedProductsProvider);
    final isSaved = wishlist.any((p) => p.id == product.id);
    final hasOldPrice = product.oldPrice != null && product.oldPrice! > product.price;
    final hasDiscount = product.discountPercentage.isNotEmpty || hasOldPrice;
    final discountText = product.discountPercentage.isNotEmpty
        ? '-${product.discountPercentage}'
        : (hasOldPrice
            ? '-${(((product.oldPrice! - product.price) / product.oldPrice!) * 100).round()}%'
            : '');

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth;
        // Responsive image size adapting to screen width (e.g. narrow phone vs tablet)
        final imageWidth = cardWidth < 340 ? 98.0 : (cardWidth < 380 ? 104.0 : 112.0);
        final imageHeight = cardWidth < 340 ? 94.0 : (cardWidth < 380 ? 98.0 : 102.0);
        final gap = cardWidth < 340 ? 10.0 : 12.0;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(
                  product: product,
                  heroTag: 'cat_${product.id}',
                ),
              ),
            ),
            child: Container(
              constraints: const BoxConstraints(minHeight: 120),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE2EBE3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── 1. Responsive Product Image with Discount Badge ──
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: imageWidth,
                            height: imageHeight,
                            color: const Color(0xFFF3F4F6),
                            child: product.image.isNotEmpty
                                ? ImageHelper.buildNetworkImage(
                                    url: product.image,
                                    fit: BoxFit.cover,
                                    width: imageWidth,
                                    height: imageHeight,
                                    cacheWidth: 320,
                                    cacheHeight: 280,
                                  )
                                : const Center(
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      color: Color(0xFF9CA3AF),
                                      size: 28,
                                    ),
                                  ),
                          ),
                        ),
                        // Discount Badge
                        if (hasDiscount && discountText.isNotEmpty)
                          Positioned(
                            top: 6,
                            left: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5.5,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD92332),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                discountText,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    SizedBox(width: gap),

                    // ── 2. Flexible Product Details Column ──
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Price Area
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (hasOldPrice)
                                Text(
                                  '${product.formattedOldPrice} ETB',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    color: const Color(0xFF9CA3AF),
                                    decoration: TextDecoration.lineThrough,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'ETB ${product.formattedPrice}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF176B3A),
                                        height: 1.15,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (product.effectiveUnit.isNotEmpty && product.effectiveUnit != 'item') ...[
                                    const SizedBox(width: 4),
                                    Text(
                                      '/ ${product.effectiveUnit}',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),

                          // Product Title (max 2 lines with graceful ellipsis)
                          Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF202B25),
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),

                          // ── 3. Category Pill & Actions Row (Never Overflows) ──
                          Row(
                            children: [
                              // Category Tag (Bounded by Expanded with ellipsis)
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F7F1),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: const Color(0xFFE2EBE3),
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Text(
                                      context.trCategory(
                                        product.category.isNotEmpty ? product.category : 'General',
                                      ),
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFF176B3A),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),

                              // Wishlist Button
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  ref.read(savedProductsProvider.notifier).toggleWishlist(product);
                                  final l10n = AppLocalizations.of(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(isSaved
                                          ? (l10n?.removedFromSaved ?? 'Removed from wishlist')
                                          : (l10n?.addedToSaved ?? 'Saved to wishlist')),
                                      duration: const Duration(seconds: 1),
                                      backgroundColor: const Color(0xFF176B3A),
                                      behavior: SnackBarBehavior.floating,
                                      margin: const EdgeInsets.all(20),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: isSaved ? const Color(0xFFE8F5E9) : Colors.transparent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                    size: 19,
                                    color: isSaved ? const Color(0xFF176B3A) : const Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),

                              // Shopping Cart Action Button
                              GestureDetector(
                                onTap: () {
                                  HapticFeedback.mediumImpact();
                                  ref.read(cartProvider.notifier).addToCart(product, 1);
                                  final l10n = AppLocalizations.of(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n?.addedToCart ?? 'Added to cart'),
                                      duration: const Duration(seconds: 1),
                                      backgroundColor: const Color(0xFF176B3A),
                                      behavior: SnackBarBehavior.floating,
                                      margin: const EdgeInsets.all(20),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE8F5E9),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.shopping_cart_outlined,
                                    size: 17,
                                    color: Color(0xFF176B3A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
