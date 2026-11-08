import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/new_chat_room_screen.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;
  final String? heroTag;

  const ProductDetailScreen({super.key, required this.product, this.heroTag});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  bool _isStartingChat = false;

  Future<void> _launchWhatsApp(String phone, String productTitle) async {
    String cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) {
      cleaned = "251911000000";
    }
    final text = Uri.encodeComponent("Hello! I am interested in ordering '${productTitle}' from Green Africa Farm.");
    final url = Uri.parse("https://wa.me/$cleaned?text=$text");
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open WhatsApp: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _launchTelegram(String telegramInput) async {
    String handle = telegramInput.trim();
    if (handle.startsWith('@')) {
      handle = handle.substring(1);
    }
    Uri url;
    if (handle.startsWith('http://') || handle.startsWith('https://')) {
      url = Uri.parse(handle);
    } else if (handle.isNotEmpty) {
      url = Uri.parse("https://t.me/$handle");
    } else {
      url = Uri.parse("https://t.me/greenafricafarm");
    }

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open Telegram: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _handleMessageMerchant(BuildContext context, WidgetRef ref) async {
    final isLoggedIn = await TokenService.hasToken();
    
    if (!isLoggedIn) {
      _showLoginRequiredDialog(context);
      return;
    }

    setState(() => _isStartingChat = true);

    try {
      // Determine merchant ID from product
      String targetMerchantId = widget.product.merchantId;

      print('🚀 Starting chat for product: ${widget.product.id}, merchant: $targetMerchantId');

      if (targetMerchantId.isEmpty) {
        throw Exception('This product has no marketplace Admin assigned');
      }

      final myUserId = await TokenService.getUserId();
      if (myUserId != null && myUserId == targetMerchantId) {
        throw Exception('You are managing this product');
      }

      // Use NEW chat system
      final thread = await ref.read(newChatServiceProvider).startProductChat(
        productId: widget.product.id,
        merchantId: targetMerchantId,
      );

      if (mounted) {
        setState(() => _isStartingChat = false);
        if (thread != null) {
          print('✅ Thread created: ${thread.id}');
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewChatRoomScreen(
                threadId: thread.id,
                productTitle: widget.product.name,
                merchantName: thread.otherUserName,
              ),
            ),
          );
        } else {
          print('❌ Failed to create thread');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Could not initiate chat with Marketplace Admin"),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error starting chat: $e');
      if (mounted) {
        setState(() => _isStartingChat = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  void _showLoginRequiredDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.green.shade700, size: 60),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.signIn,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                color: const Color(0xFF1B1B1B),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.signInToAccess,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/login');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: Text(
                  l10n.login.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                l10n.cancel,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }



  void _showFullScreenImage(BuildContext context) {
    if (widget.product.image.isEmpty) return;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black, 
            iconTheme: const IconThemeData(color: Colors.white),
            elevation: 0,
          ),
          body: Center(
            child: InteractiveViewer(
              child: ImageHelper.buildNetworkImage(
                imageUrl: widget.product.image,
                fit: BoxFit.contain,
                cacheWidth: 1200,
                placeholder: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: const Icon(Icons.broken_image_rounded, color: Colors.white, size: 80),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedProducts = ref.watch(savedProductsProvider);
    final isSaved = savedProducts.any((p) => p.id == widget.product.id);

    return Scaffold(
      backgroundColor: AppColors.marketplaceCanvas,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageHeader(context, isSaved),
                  Transform.translate(
                    offset: const Offset(0, -20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildProductInfo(),
                      ],
                    ),
                  ),
                  _buildDescription(),
                  _buildAdminContactSection(),
                  _buildRelatedProducts(),
                  const SizedBox(height: 120), 
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomNavigationBar(context),
          ),
        ],
      ),
    );
  }

  Widget _buildImageHeader(BuildContext context, bool isSaved) {
    return Stack(
      children: [
        GestureDetector(
          onTap: widget.product.image.isNotEmpty ? () => _showFullScreenImage(context) : null,
          child: Hero(
            tag: widget.heroTag ?? widget.product.id,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.45,
              width: double.infinity,
              color: Colors.grey.shade200,
              child: widget.product.image.isNotEmpty
                  ? ImageHelper.buildNetworkImage(
                      imageUrl: widget.product.image,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      cacheWidth: 800,
                      placeholder: const Center(
                        child: CircularProgressIndicator(color: Colors.green),
                      ),
                      errorWidget: Center(
                        child: Icon(
                          Icons.broken_image_rounded,
                          color: Colors.green.shade700,
                          size: 80,
                        ),
                      ),
                    )
                  : Center(
                      child: Icon(
                        Icons.eco_rounded,
                        color: Colors.green.shade700,
                        size: 80,
                      ),
                    ),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circleButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                _circleButton(
                  isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  () {
                    ref.read(savedProductsProvider.notifier).toggleWishlist(widget.product);
                  },
                  iconColor: isSaved ? Colors.red : Colors.white,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap, {Color iconColor = Colors.white}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.3),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
    );
  }

  Widget _buildProductInfo() {
    final hasDiscount = widget.product.discountPercentage.isNotEmpty;
    final unitLabel = widget.product.unit.trim().isNotEmpty
        ? widget.product.unit
        : 'kg';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.product.category.toUpperCase(),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryGreen,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.product.name,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF111827),
              height: 1.25,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                '${widget.product.formattedPrice} ETB',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryGreen,
                ),
              ),
              Text(
                'per $unitLabel',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
              if (widget.product.oldPrice != null &&
                  widget.product.oldPrice! > widget.product.price)
                Text(
                  '${widget.product.formattedOldPrice} ETB',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    color: Colors.grey.shade400,
                    decoration: TextDecoration.lineThrough,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              if (hasDiscount)
                Text(
                  '${widget.product.discountPercentage} off',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFB45309),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.grey.shade200, height: 1),
          const SizedBox(height: 12),
          _buildStockLine(),
        ],
      ),
    );
  }

  Widget _buildStockLine() {
    final available = widget.product.isAvailable;
    final stockColor =
        available ? AppColors.primaryGreen : const Color(0xFFDC2626);

    return Row(
      children: [
        Icon(
          available ? Icons.circle : Icons.cancel_outlined,
          size: 10,
          color: stockColor,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            available
                ? 'In stock · ${widget.product.stockCount} available'
                : 'Out of stock',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: stockColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescription() {
    final l10n = AppLocalizations.of(context)!;
    String cleanDescription = widget.product.description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .trim();

    if (cleanDescription.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: Colors.grey.shade200, height: 32),
          Text(
            l10n.aboutThisHarvest,
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            cleanDescription,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey.shade700,
              height: 1.65,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminContactSection() {
    final adminName = widget.product.adminName.isNotEmpty
        ? widget.product.adminName
        : 'Marketplace Operations Admin';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFE9F7EC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFC7EBD0), width: 1.2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Color(0xFF168442),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Managed by $adminName',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: const Color(0xFF075C32),
                        ),
                      ),
                      Text(
                        'Direct Green Africa Marketplace Manager',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Questions about bulk purchase, harvesting dates, or shipping? Contact the responsible Marketplace Admin directly:',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: const Color(0xFF202B25),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _launchWhatsApp(
                      widget.product.adminWhatsapp,
                      widget.product.name,
                    ),
                    icon: const Icon(Icons.chat_rounded, color: Colors.white, size: 18),
                    label: Text(
                      'WhatsApp',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _launchTelegram(
                      widget.product.adminTelegram,
                    ),
                    icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                    label: Text(
                      'Telegram',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0088CC),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedProducts() {
    return Consumer(
      builder: (context, ref, child) {
        final productsAsync = ref.watch(productsProvider);
        
        return productsAsync.when(
          loading: () => const SizedBox(
            height: 200,
            child: Center(child: CircularProgressIndicator(color: Colors.green)),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (allProducts) {
            final relatedProducts = allProducts
                .where((p) => p.category == widget.product.category && p.id != widget.product.id)
                .take(5)
                .toList();
            
            if (relatedProducts.isEmpty) {
              return const SizedBox.shrink();
            }
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    AppLocalizations.of(context)!.moreFromFarm,
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: const Color(0xFF1B1B1B),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 20),
                    itemCount: relatedProducts.length,
                    itemBuilder: (context, index) {
                      final product = relatedProducts[index];
                      return GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product)),
                        ),
                        child: Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderSoft),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                                  child: product.image.isNotEmpty
                                      ? ImageHelper.buildNetworkImage(
                                          imageUrl: product.image,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          cacheWidth: 350,
                                          placeholder: Container(
                                            color: Colors.grey.shade100,
                                            child: const Center(
                                              child: SizedBox(
                                                width: 16,
                                                height: 16,
                                                child: CircularProgressIndicator(color: Colors.green, strokeWidth: 2),
                                              ),
                                            ),
                                          ),
                                          errorWidget: Container(
                                            color: Colors.grey.shade100,
                                            child: const Icon(Icons.broken_image_rounded, color: Colors.green),
                                          ),
                                        )
                                      : Container(color: Colors.grey.shade100, child: const Icon(Icons.eco_rounded, color: Colors.green)),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      '${product.formattedPrice} ETB',
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildBottomNavigationBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final savedProducts = ref.watch(savedProductsProvider);
    final isSaved = savedProducts.any((p) => p.id == widget.product.id);
    
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 10,
        bottom: MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -3)),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              ref.read(savedProductsProvider.notifier).toggleWishlist(widget.product);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(isSaved ? l10n.removedFromSaved : l10n.addedToSaved),
                  duration: const Duration(seconds: 1),
                  backgroundColor: AppColors.primaryGreen,
                  behavior: SnackBarBehavior.floating,
                  margin: const EdgeInsets.all(20),
                ),
              );
            },
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2EBE3), width: 1.5),
              ),
              child: Icon(
                isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isSaved ? Colors.red.shade500 : Colors.grey.shade400,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // WhatsApp quick icon button
          GestureDetector(
            onTap: () => _launchWhatsApp(widget.product.adminWhatsapp, widget.product.name),
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF25D366),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: const Color(0xFF25D366).withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: const Icon(Icons.chat_rounded, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 8),
          // Telegram quick icon button
          GestureDetector(
            onTap: () => _launchTelegram(widget.product.adminTelegram),
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: const Color(0xFF0088CC),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: const Color(0xFF0088CC).withOpacity(0.3), blurRadius: 6, offset: const Offset(0, 2)),
                ],
              ),
              child: const Icon(Icons.send_rounded, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isStartingChat ? null : () => _handleMessageMerchant(context, ref),
                icon: _isStartingChat
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.forum_rounded, color: Colors.white, size: 18),
                label: Text(
                  _isStartingChat ? l10n.connecting : 'Chat with Admin',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13, letterSpacing: 0.2),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF168442),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
