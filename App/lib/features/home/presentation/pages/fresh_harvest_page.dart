import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/new_chat_room_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/login_screen.dart';
import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_detail.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import '../widgets/product_skeleton.dart';

class FreshHarvestPage extends ConsumerStatefulWidget {
  const FreshHarvestPage({super.key});

  @override
  ConsumerState<FreshHarvestPage> createState() => _FreshHarvestPageState();
}

class _FreshHarvestPageState extends ConsumerState<FreshHarvestPage>
    with TickerProviderStateMixin {
  String _sortBy = 'A-Z';
  bool _showFilter = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final productsAsync = ref.watch(productsProvider);
    final savedProducts = ref.watch(savedProductsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.green.shade700),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n?.freshHarvest ?? 'Fresh Harvest',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.green.shade900,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(productsProvider);
          await ref.read(productsProvider.future);
        },
        color: Colors.green.shade700,
        backgroundColor: Colors.white,
        child: productsAsync.when(
          loading: () => const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.only(top: 16),
              child: HomeProductsFeedSkeleton(count: 6),
            ),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              l10n?.errorLoadingProducts ?? 'Error loading products',
              style: GoogleFonts.plusJakartaSans(color: Colors.grey),
            ),
          ),
          data: (products) {
            // Take first 20 products and reverse to show recently added first
            var displayProducts = products.take(20).toList().reversed.toList();

            // Apply sorting
            if (_sortBy == 'A-Z') {
              displayProducts.sort((a, b) => a.name.compareTo(b.name));
            } else if (_sortBy == 'Price: Low to High') {
              displayProducts.sort((a, b) => a.price.compareTo(b.price));
            } else if (_sortBy == 'Price: High to Low') {
              displayProducts.sort((a, b) => b.price.compareTo(a.price));
            }

            if (displayProducts.isEmpty) {
              return Center(
                child: Text(
                  l10n?.noProductsAvailable ?? 'No products available',
                  style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                ),
              );
            }

            return Column(
              children: [
                // Filter Toggle Button
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  color: Colors.white,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n?.filtersLabel ?? 'Filters',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _showFilter = !_showFilter),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _showFilter
                                ? Icons.expand_less_rounded
                                : Icons.expand_more_rounded,
                            color: Colors.green.shade700,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Filter Bar with Icons - Scrollable (Conditional)
                if (_showFilter)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    color: Colors.white,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      physics: const BouncingScrollPhysics(),
                      child: Row(
                        children: [
                          Text(
                            l10n?.sortByPrefix ?? 'Sort by: ',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // A-Z Filter
                          GestureDetector(
                            onTap: () => setState(() => _sortBy = 'A-Z'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _sortBy == 'A-Z'
                                    ? Colors.green.shade600
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.sort_by_alpha_rounded,
                                    color: _sortBy == 'A-Z'
                                        ? Colors.white
                                        : Colors.grey.shade600,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n?.filterAZ ?? 'A-Z',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _sortBy == 'A-Z'
                                          ? Colors.white
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Price Low to High
                          GestureDetector(
                            onTap: () =>
                                setState(() => _sortBy = 'Price: Low to High'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _sortBy == 'Price: Low to High'
                                    ? Colors.green.shade600
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.trending_up_rounded,
                                    color: _sortBy == 'Price: Low to High'
                                        ? Colors.white
                                        : Colors.grey.shade600,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n?.lowHigh ?? 'Low-High',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _sortBy == 'Price: Low to High'
                                          ? Colors.white
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Price High to Low
                          GestureDetector(
                            onTap: () =>
                                setState(() => _sortBy = 'Price: High to Low'),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: _sortBy == 'Price: High to Low'
                                    ? Colors.green.shade600
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.trending_down_rounded,
                                    color: _sortBy == 'Price: High to Low'
                                        ? Colors.white
                                        : Colors.grey.shade600,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    l10n?.highLow ?? 'High-Low',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: _sortBy == 'Price: High to Low'
                                          ? Colors.white
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Products Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: ProductGridMetrics.delegate(
                      context,
                      reservedTop: 120,
                      reservedBottom: 24,
                    ),
                    itemCount: displayProducts.length,
                    itemBuilder: (context, index) {
                      final product = displayProducts[index];
                      final isSaved = savedProducts.any(
                        (p) => p.id == product.id,
                      );

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Image with Like Button
                            Expanded(
                              flex: 14,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ProductDetailScreen(product: product),
                                    ),
                                  );
                                },
                                child: Stack(
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(20),
                                            ),
                                        color: Colors.grey.shade200,
                                      ),
                                      child: ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(20),
                                            ),
                                        child: product.image.isNotEmpty
                                            ? ImageHelper.buildNetworkImage(
                                                imageUrl: product.image,
                                                width: double.infinity,
                                                height: double.infinity,
                                                fit: BoxFit.cover,
                                                cacheWidth: 400,
                                                placeholder: Container(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  color: Colors.grey.shade200,
                                                  child: Center(
                                                    child: SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child:
                                                          CircularProgressIndicator(
                                                            color: Colors
                                                                .green
                                                                .shade700,
                                                            strokeWidth: 2,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                errorWidget: Container(
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  color: Colors.grey.shade200,
                                                  child: Icon(
                                                    Icons.eco_rounded,
                                                    color:
                                                        Colors.green.shade700,
                                                    size: 50,
                                                  ),
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () {
                                          ref
                                              .read(
                                                savedProductsProvider.notifier,
                                              )
                                              .toggleWishlist(product);
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.1,
                                                ),
                                                blurRadius: 8,
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            isSaved
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            size: 20,
                                            color: isSaved
                                                ? Colors.red
                                                : Colors.grey.shade400,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // Product Info
                            Expanded(
                              flex: 8,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${product.price} ETB',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 11,
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 32,
                                      child: ElevatedButton.icon(
                                        onPressed: () async {
                                          final authState = ref.read(
                                            authProvider,
                                          );
                                          if (authState.value == null) {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    const LoginScreen(),
                                              ),
                                            );
                                            return;
                                          }

                                          final merchantId = product.merchantId;
                                          if (merchantId.isEmpty) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n?.chatNotAvailable ??
                                                      'Chat not available for this item',
                                                ),
                                                duration: const Duration(seconds: 2),
                                                behavior:
                                                    SnackBarBehavior.floating,
                                              ),
                                            );
                                            return;
                                          }

                                          try {
                                            final thread = await ref
                                                .read(newChatServiceProvider)
                                                .startProductChat(
                                                  productId: product.id,
                                                  merchantId: merchantId,
                                                );

                                            ref.invalidate(unreadCountProvider);
                                            ref.invalidate(
                                              chatContactsProvider,
                                            );
                                            ref.invalidate(
                                              productThreadsProvider(
                                                merchantId,
                                              ),
                                            );

                                            if (context.mounted &&
                                                thread != null) {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      NewChatRoomScreen(
                                                        threadId: thread.id,
                                                        productTitle:
                                                            product.name,
                                                        merchantName: thread
                                                            .otherUserName,
                                                      ),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    l10n?.errorWithMessage(e.toString()) ??
                                                        'Error: $e',
                                                  ),
                                                  backgroundColor:
                                                      Colors.red.shade700,
                                                ),
                                              );
                                            }
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 14,
                                          color: Colors.white,
                                        ),
                                        label: Text(
                                          l10n?.chatLabel ?? 'Chat',
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(
                                            0xFF0F766E,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          elevation: 0,
                                          padding: EdgeInsets.zero,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
