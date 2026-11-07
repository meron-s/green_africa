import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_product_card_shell.dart';
import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/cart/presentation/providers/cart_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'product_detail.dart';

class ProductCard extends ConsumerWidget {
  final Product product;
  final String? heroTag;

  const ProductCard({super.key, required this.product, this.heroTag});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(savedProductsProvider);
    final isSaved = wishlist.any((p) => p.id == product.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: MarketplaceProductCardShell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product, heroTag: heroTag),
          ),
        ),
        imageSection: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: heroTag ?? product.id,
              child: ImageHelper.buildNetworkImage(
                url: product.image,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                cacheWidth: 520,
                cacheHeight: 680,
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF15803D),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  product.discountPercentage.isNotEmpty
                      ? '-${product.discountPercentage}'
                      : '-15%',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () {
                  ref.read(savedProductsProvider.notifier).toggleWishlist(product);
                  final l10n = AppLocalizations.of(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isSaved
                          ? (l10n?.removedFromSaved ?? 'Removed from wishlist')
                          : (l10n?.addedToSaved ?? 'Saved to wishlist')),
                      duration: const Duration(seconds: 1),
                      backgroundColor: const Color(0xFF15803D),
                      behavior: SnackBarBehavior.floating,
                      margin: const EdgeInsets.all(20),
                    ),
                  );
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Icon(
                    isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 16,
                    color: isSaved ? Colors.red : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ),
          ],
        ),
        footer: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF111827),
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (product.oldPrice != null) ...[
                          Text(
                            '${product.formattedOldPrice} ETB',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              color: const Color(0xFF9CA3AF),
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(height: 1),
                        ],
                        Text(
                          '${product.formattedPrice} ETB',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF15803D),
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ref.read(cartProvider.notifier).addToCart(product, 1);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Added to cart'),
                          duration: Duration(seconds: 1),
                          backgroundColor: Color(0xFF15803D),
                          behavior: SnackBarBehavior.floating,
                          margin: EdgeInsets.all(20),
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
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
