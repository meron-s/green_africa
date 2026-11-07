import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_product_card_shell.dart';
import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/new_chat_room_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/login_screen.dart';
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Flexible(
                    fit: FlexFit.loose,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: MarketplaceProductCategoryTag(
                        category: product.category,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ProductCardMessageButton(product: product),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCardMessageButton extends ConsumerWidget {
  final Product product;

  const _ProductCardMessageButton({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () async {
        final authState = ref.read(authProvider);
        if (authState.value == null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
          return;
        }

        final merchantId = product.merchantId;
        if (merchantId.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Merchant chat not available for this item'),
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }

        try {
          final thread = await ref.read(newChatServiceProvider).startProductChat(
            productId: product.id,
            merchantId: merchantId,
          );

          ref.invalidate(unreadCountProvider);
          ref.invalidate(chatContactsProvider);
          ref.invalidate(productThreadsProvider(merchantId));

          if (context.mounted && thread != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NewChatRoomScreen(
                  threadId: thread.id,
                  productTitle: product.name,
                  merchantName: thread.otherUserName,
                ),
              ),
            );
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $e'),
                backgroundColor: Colors.red.shade700,
              ),
            );
          }
        }
      },
      child: const Padding(
        padding: EdgeInsets.only(bottom: 1),
        child: Icon(
          Icons.chat_bubble_outline_rounded,
          size: 18,
          color: MarketplaceProductUi.metaColor,
        ),
      ),
    );
  }
}
