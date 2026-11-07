import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_product_card_shell.dart';
import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_detail.dart';

class CompactProductCard extends ConsumerWidget {
  final Product product;

  const CompactProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(savedProductsProvider);
    final isSaved = wishlist.any((p) => p.id == product.id);

    return MarketplaceProductCardShell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
      ),
      imageSection: Stack(
        fit: StackFit.expand,
        children: [
          product.image.isNotEmpty
              ? ImageHelper.buildNetworkImage(
                  imageUrl: product.image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: 480,
                  cacheHeight: 640,
                )
              : ColoredBox(
                  color: const Color(0xFFF3F4F6),
                  child: Icon(
                    Icons.eco_rounded,
                    color: MarketplaceProductUi.priceGreen,
                    size: 40,
                  ),
                ),
          if (product.discountPercentage.isNotEmpty)
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: MarketplaceProductUi.accentOrange,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '-${product.discountPercentage}',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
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
                final l10n = AppLocalizations.of(context)!;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isSaved ? l10n.removedFromSaved : l10n.addedToSaved),
                    duration: const Duration(seconds: 1),
                    backgroundColor: MarketplaceProductUi.priceGreen,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(20),
                  ),
                );
              },
              child: Icon(
                isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                size: 20,
                color: isSaved ? MarketplaceProductUi.accentOrange : Colors.white,
                shadows: const [
                  Shadow(color: Colors.black26, blurRadius: 4),
                ],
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
              'ETB ${product.formattedPrice}',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: MarketplaceProductUi.priceGreen,
                height: 1.1,
              ),
            ),
            if (product.oldPrice != null) ...[
              const SizedBox(height: 2),
              Text(
                '${product.formattedOldPrice} ETB',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  color: MarketplaceProductUi.metaColor,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: MarketplaceProductUi.titleColor,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 6),
            MarketplaceProductCategoryTag(category: product.category),
          ],
        ),
      ),
    );
  }
}
