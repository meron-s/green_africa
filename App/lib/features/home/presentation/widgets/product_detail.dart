import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:share_plus/share_plus.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final Product product;
  final String? heroTag;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.heroTag,
  });

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  final PageController _pageController = PageController();
  int _activeImageIndex = 0;
  bool _isStartingChat = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  List<String> get _galleryImages {
    final list = widget.product.images;
    if (list.isNotEmpty) return list;
    if (widget.product.image.isNotEmpty) return [widget.product.image];
    return const [];
  }

  Future<void> _launchWhatsApp(String phone, String productTitle, String productId) async {
    HapticFeedback.lightImpact();
    String cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.startsWith('0')) {
      cleaned = '251${cleaned.substring(1)}';
    } else if (cleaned.length == 9 && (cleaned.startsWith('9') || cleaned.startsWith('7'))) {
      cleaned = '251$cleaned';
    }
    if (cleaned.isEmpty) {
      cleaned = "251961647532";
    }
    final text = Uri.encodeComponent(
      "Hello! I am interested in inquiring about '$productTitle' (ID: $productId) on Green Africa Farm.",
    );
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

  Future<void> _launchTelegram(String telegramInput, String productTitle, String productId) async {
    HapticFeedback.lightImpact();
    String input = telegramInput.trim();
    if (input.startsWith('@')) {
      input = input.substring(1);
    }
    final text = Uri.encodeComponent(
      "Hello! I am interested in inquiring about '$productTitle' (ID: $productId) on Green Africa Farm.",
    );

    Uri webUrl;
    Uri? appUrl;

    if (input.startsWith('http://') || input.startsWith('https://')) {
      final sep = input.contains('?') ? '&' : '?';
      webUrl = Uri.parse("$input${sep}text=$text");
    } else if (RegExp(r'^[0-9+]+$').hasMatch(input)) {
      String cleaned = input.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleaned.startsWith('0')) {
        cleaned = '251${cleaned.substring(1)}';
      } else if (cleaned.length == 9 && (cleaned.startsWith('9') || cleaned.startsWith('7'))) {
        cleaned = '251$cleaned';
      }
      if (cleaned.isEmpty) {
        cleaned = '251961647532';
      }
      appUrl = Uri.parse("tg://resolve?phone=$cleaned");
      webUrl = Uri.parse("https://t.me/+$cleaned?text=$text");
    } else if (input.isNotEmpty) {
      appUrl = Uri.parse("tg://resolve?domain=$input");
      webUrl = Uri.parse("https://t.me/$input?text=$text");
    } else {
      appUrl = Uri.parse("tg://resolve?phone=251961647532");
      webUrl = Uri.parse("https://t.me/+251961647532?text=$text");
    }

    try {
      if (appUrl != null && await canLaunchUrl(appUrl)) {
        await launchUrl(appUrl, mode: LaunchMode.externalApplication);
        return;
      }
      if (await canLaunchUrl(webUrl)) {
        await launchUrl(webUrl, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(webUrl, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      try {
        await launchUrl(webUrl, mode: LaunchMode.platformDefault);
      } catch (err) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not open Telegram: $err'),
              backgroundColor: Colors.red.shade700,
            ),
          );
        }
      }
    }
  }

  void _handleShareProduct() async {
    HapticFeedback.lightImpact();
    final name = widget.product.name;
    final price = widget.product.formattedPrice;
    final text = "Check out $name ($price ETB) on Green Africa Farm Marketplace!";
    try {
      // ignore: deprecated_member_use
      await Share.share(text, subject: name);
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product link copied to clipboard!'),
            backgroundColor: Color(0xFF176B3A),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _handleMessageMerchant(WidgetRef ref) async {
    final isLoggedIn = await TokenService.hasToken();

    if (!mounted) return;
    if (!isLoggedIn) {
      _showLoginRequiredDialog(context);
      return;
    }

    setState(() => _isStartingChat = true);

    try {
      final targetMerchantId = widget.product.merchantId.isNotEmpty
          ? widget.product.merchantId
          : '0ed7e4a4-7abe-457b-b840-69008542dae7';

      final myUserId = await TokenService.getUserId();
      if (myUserId != null && myUserId == targetMerchantId) {
        throw Exception('You are managing this product');
      }

      final thread = await ref.read(newChatServiceProvider).startProductChat(
        productId: widget.product.id,
        merchantId: targetMerchantId,
      );

      if (!mounted) return;
      setState(() => _isStartingChat = false);
      if (thread != null) {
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Could not initiate chat with Marketplace Admin"),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isStartingChat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: Colors.red.shade700,
        ),
      );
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
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                color: Colors.green.shade700,
                size: 60,
              ),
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
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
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

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    if (imageUrl.isEmpty) return;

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
                imageUrl: imageUrl,
                fit: BoxFit.contain,
                cacheWidth: 1200,
                placeholder: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                errorWidget: const Icon(
                  Icons.broken_image_rounded,
                  color: Colors.white,
                  size: 80,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon() {
    switch (widget.product.categoryType) {
      case ProductCategoryType.vehicle:
        return Icons.directions_car_rounded;
      case ProductCategoryType.property:
        return Icons.apartment_rounded;
      case ProductCategoryType.phone:
        return Icons.phone_android_rounded;
      case ProductCategoryType.electronics:
        return Icons.devices_other_rounded;
      case ProductCategoryType.furniture:
        return Icons.chair_rounded;
      case ProductCategoryType.fruit:
        return Icons.eco_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  IconData _getHighlightIcon() {
    switch (widget.product.categoryType) {
      case ProductCategoryType.vehicle:
        return Icons.speed_rounded;
      case ProductCategoryType.property:
        return Icons.home_work_rounded;
      case ProductCategoryType.phone:
        return Icons.smartphone_rounded;
      case ProductCategoryType.electronics:
        return Icons.memory_rounded;
      case ProductCategoryType.furniture:
        return Icons.chair_rounded;
      case ProductCategoryType.fruit:
        return Icons.inventory_2_rounded;
      default:
        return Icons.verified_outlined;
    }
  }

  String _getHighlightTitle() {
    final attrs = widget.product.attributes;
    switch (widget.product.categoryType) {
      case ProductCategoryType.vehicle:
        final year = attrs['year']?.toString();
        final transmission = attrs['transmission']?.toString();
        if (year != null && year.isNotEmpty && transmission != null && transmission.isNotEmpty) {
          return '$year • $transmission';
        }
        if (transmission != null && transmission.isNotEmpty) return transmission;
        if (year != null && year.isNotEmpty) return '$year Model';
        return attrs['condition']?.toString() ?? 'Verified Vehicle';

      case ProductCategoryType.property:
        final propType = attrs['propertyType']?.toString() ?? 'Real Estate';
        final bedrooms = attrs['bedrooms']?.toString();
        if (bedrooms != null && bedrooms.isNotEmpty) {
          return '$propType • $bedrooms Beds';
        }
        return propType;

      case ProductCategoryType.phone:
        final storage = attrs['storage']?.toString();
        final ram = attrs['ram']?.toString();
        if (storage != null && storage.isNotEmpty && ram != null && ram.isNotEmpty) {
          return '$storage / $ram RAM';
        }
        if (storage != null && storage.isNotEmpty) return storage;
        return attrs['brand']?.toString() ?? 'Mobile Device';

      case ProductCategoryType.electronics:
        final brand = attrs['brand']?.toString();
        final model = attrs['model']?.toString();
        if (brand != null && brand.isNotEmpty && model != null && model.isNotEmpty) {
          return '$brand $model';
        }
        if (brand != null && brand.isNotEmpty) return brand;
        return 'Electronics & Tech';

      case ProductCategoryType.furniture:
        final material = attrs['material']?.toString();
        final type = attrs['type']?.toString();
        if (material != null && material.isNotEmpty) return material;
        if (type != null && type.isNotEmpty) return type;
        return 'Furniture & Living';

      case ProductCategoryType.fruit:
        final packaging = attrs['packaging']?.toString();
        if (packaging != null && packaging.isNotEmpty) return packaging;
        final nameLower = widget.product.name.toLowerCase();
        if (nameLower.contains('strawberr')) return '10 Punnets';
        if (widget.product.unit.isNotEmpty && widget.product.unit.toLowerCase() != 'kg') {
          return '1 ${widget.product.unit.toUpperCase()} Pack';
        }
        return 'Fresh Harvest Pack';

      default:
        return 'Verified Listing';
    }
  }

  String _getHighlightSubtitle() {
    final attrs = widget.product.attributes;
    switch (widget.product.categoryType) {
      case ProductCategoryType.vehicle:
        final mileage = attrs['mileage']?.toString();
        final fuel = attrs['fuelType']?.toString();
        if (mileage != null && mileage.isNotEmpty && fuel != null && fuel.isNotEmpty) {
          return '$mileage • $fuel';
        }
        if (mileage != null && mileage.isNotEmpty) return mileage;
        if (fuel != null && fuel.isNotEmpty) return fuel;
        return attrs['condition']?.toString() ?? 'Inspected & Ready';

      case ProductCategoryType.property:
        final area = attrs['area']?.toString();
        final loc = attrs['location']?.toString();
        if (area != null && area.isNotEmpty) return area;
        if (loc != null && loc.isNotEmpty) return loc;
        return 'Prime Location';

      case ProductCategoryType.phone:
        final cond = attrs['condition']?.toString();
        final battery = attrs['batteryHealth']?.toString();
        if (battery != null && battery.isNotEmpty) {
          return cond != null ? '$cond • Battery $battery' : 'Battery $battery';
        }
        return cond ?? 'Original Tested';

      case ProductCategoryType.electronics:
        final warranty = attrs['warranty']?.toString();
        final cond = attrs['condition']?.toString();
        if (warranty != null && warranty.isNotEmpty) {
          return cond != null ? '$cond • $warranty' : warranty;
        }
        return cond ?? 'Quality Tested';

      case ProductCategoryType.furniture:
        final dims = attrs['dimensions']?.toString();
        final cond = attrs['condition']?.toString();
        if (dims != null && dims.isNotEmpty) return dims;
        return cond ?? 'Quality Craftsmanship';

      case ProductCategoryType.fruit:
        final weight = attrs['weight']?.toString();
        if (weight != null && weight.isNotEmpty) {
          return '($weight net weight)';
        }
        final unit = widget.product.effectiveUnit;
        return '(1 $unit net weight)';

      default:
        return 'Ready for delivery';
    }
  }

  String _getCategorySectionHeading() {
    switch (widget.product.categoryType) {
      case ProductCategoryType.vehicle:
        return 'Vehicle Details';
      case ProductCategoryType.property:
        return 'Property Details';
      case ProductCategoryType.phone:
        return 'Device Specifications';
      case ProductCategoryType.electronics:
        return 'Technical Specifications';
      case ProductCategoryType.furniture:
        return 'Furniture & Appliance Details';
      case ProductCategoryType.fruit:
        return 'About this Fruit';
      default:
        return 'Product Details';
    }
  }

  String _getDefaultDescription() {
    switch (widget.product.categoryType) {
      case ProductCategoryType.vehicle:
        return "Authentic, inspected vehicle in verified condition. Fully documented, maintained, and ready for immediate ownership transfer.";
      case ProductCategoryType.property:
        return "Prime property listing verified on Green Africa Farm marketplace. Inquire directly for scheduled viewings and deed documentation.";
      case ProductCategoryType.phone:
        return "Authentic and thoroughly inspected mobile device. Unlocked, verified hardware components, and backed by seller warranty.";
      case ProductCategoryType.electronics:
        return "Tested electronic equipment in optimal working order, supplied with standard components and verified condition.";
      case ProductCategoryType.furniture:
        return "High-grade furniture crafted for elegance, comfort, and durability to enhance residential or office interiors.";
      case ProductCategoryType.fruit:
        return "Handpicked sweet and fresh ${widget.product.name.toLowerCase()} packaged under optimal temperature control for peak quality and flavor.";
      default:
        return "Quality marketplace product inspected and verified for authenticity.";
    }
  }

  List<_SpecItem> _getCategorySpecifications() {
    final attrs = widget.product.attributes;
    final type = widget.product.categoryType;
    final List<_SpecItem> specs = [];

    void addIfPresent(String label, dynamic value, IconData icon) {
      if (value != null && value.toString().trim().isNotEmpty) {
        specs.add(_SpecItem(label: label, value: value.toString().trim(), icon: icon));
      }
    }

    switch (type) {
      case ProductCategoryType.vehicle:
        addIfPresent('Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent('Model', attrs['model'], Icons.directions_car_rounded);
        addIfPresent('Year', attrs['year'], Icons.calendar_today_rounded);
        addIfPresent('Mileage', attrs['mileage'], Icons.speed_rounded);
        addIfPresent('Fuel Type', attrs['fuelType'], Icons.local_gas_station_rounded);
        addIfPresent('Transmission', attrs['transmission'], Icons.settings_rounded);
        addIfPresent('Engine', attrs['engine'], Icons.engineering_rounded);
        addIfPresent('Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent('Location', attrs['location'], Icons.location_on_outlined);
        break;

      case ProductCategoryType.property:
        addIfPresent('Property Type', attrs['propertyType'], Icons.apartment_rounded);
        addIfPresent('Location', attrs['location'], Icons.location_on_outlined);
        addIfPresent('Area / Size', attrs['area'], Icons.square_foot_rounded);
        addIfPresent('Bedrooms', attrs['bedrooms'], Icons.bed_rounded);
        addIfPresent('Bathrooms', attrs['bathrooms'], Icons.bathtub_rounded);
        addIfPresent('Features', attrs['features'], Icons.stars_rounded);
        addIfPresent('Ownership', attrs['ownership'], Icons.gavel_rounded);
        break;

      case ProductCategoryType.phone:
        addIfPresent('Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent('Model', attrs['model'], Icons.smartphone_rounded);
        addIfPresent('Storage', attrs['storage'], Icons.sd_storage_rounded);
        addIfPresent('RAM', attrs['ram'], Icons.memory_rounded);
        addIfPresent('Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent('Battery Health', attrs['batteryHealth'], Icons.battery_charging_full_rounded);
        break;

      case ProductCategoryType.electronics:
        addIfPresent('Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent('Model', attrs['model'], Icons.devices_rounded);
        addIfPresent('Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent('Warranty', attrs['warranty'], Icons.shield_outlined);
        addIfPresent('Specifications', attrs['specs'], Icons.tune_rounded);
        break;

      case ProductCategoryType.furniture:
        addIfPresent('Type', attrs['type'], Icons.category_rounded);
        addIfPresent('Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent('Material', attrs['material'], Icons.texture_rounded);
        addIfPresent('Dimensions', attrs['dimensions'], Icons.straighten_rounded);
        addIfPresent('Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent('Features', attrs['features'], Icons.stars_rounded);
        break;

      case ProductCategoryType.fruit:
        addIfPresent('Freshness', attrs['freshness'] ?? 'Fresh Harvest', Icons.eco_rounded);
        addIfPresent('Harvest Date', attrs['harvestDate'], Icons.calendar_month_outlined);
        addIfPresent('Origin', attrs['origin'] ?? 'Ethiopia', Icons.location_on_outlined);
        addIfPresent('Packaging', attrs['packaging'], Icons.inventory_2_rounded);
        addIfPresent('Weight / Unit', attrs['weight'] ?? widget.product.effectiveUnit, Icons.scale_rounded);
        break;

      default:
        attrs.forEach((key, val) {
          if (val != null && val.toString().trim().isNotEmpty) {
            final formattedKey = key.replaceAll('_', ' ').split(' ').map((s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '').join(' ');
            addIfPresent(formattedKey, val, Icons.info_outline_rounded);
          }
        });
        break;
    }

    final knownKeys = {
      'brand', 'model', 'year', 'mileage', 'fuelType', 'transmission', 'engine', 'condition', 'location',
      'propertyType', 'area', 'bedrooms', 'bathrooms', 'features', 'ownership',
      'storage', 'ram', 'batteryHealth', 'warranty', 'specs', 'type', 'material', 'dimensions',
      'freshness', 'harvestDate', 'origin', 'packaging', 'weight'
    };
    attrs.forEach((key, val) {
      if (!knownKeys.contains(key) && val != null && val.toString().trim().isNotEmpty) {
        final formattedKey = key.replaceAll('_', ' ').split(' ').map((s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '').join(' ');
        specs.add(_SpecItem(label: formattedKey, value: val.toString().trim(), icon: Icons.tune_rounded));
      }
    });

    return specs;
  }

  @override
  Widget build(BuildContext context) {
    final savedProducts = ref.watch(savedProductsProvider);
    final isSaved = savedProducts.any((p) => p.id == widget.product.id);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImageHeader(context, isSaved),
                  Transform.translate(
                    offset: const Offset(0, -26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildProductCard(),
                        _buildCategoryDetailsSection(),
                        _buildAdminCard(),
                        _buildMoreFromSellerSection(),
                        const SizedBox(height: 110),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: _buildBottomActionBar(context, isSaved),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // 1. IMAGE HEADER & CAROUSEL (Top Area with Back, Heart, and 1/5 Pill)
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildImageHeader(BuildContext context, bool isSaved) {
    final gallery = _galleryImages;
    final totalImages = gallery.isNotEmpty ? gallery.length : 1;
    final imageHeight = MediaQuery.sizeOf(context).height * 0.44;

    return Stack(
      children: [
        // Swipable or static image
        SizedBox(
          height: imageHeight,
          width: double.infinity,
          child: gallery.isNotEmpty
              ? PageView.builder(
                  controller: _pageController,
                  physics: const BouncingScrollPhysics(),
                  itemCount: gallery.length,
                  onPageChanged: (idx) {
                    setState(() => _activeImageIndex = idx);
                  },
                  itemBuilder: (context, index) {
                    final imgUrl = gallery[index];
                    return GestureDetector(
                      onTap: () => _showFullScreenImage(context, imgUrl),
                      child: Hero(
                        tag: index == 0 ? (widget.heroTag ?? widget.product.id) : '${widget.product.id}_$index',
                        child: ImageHelper.buildNetworkImage(
                          imageUrl: imgUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          cacheWidth: 900,
                          placeholder: Container(
                            color: const Color(0xFFE5EDE6),
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Color(0xFF176B3A),
                                strokeWidth: 2.5,
                              ),
                            ),
                          ),
                          errorWidget: Container(
                            color: const Color(0xFFE5EDE6),
                            child: const Center(
                              child: Icon(
                                Icons.eco_rounded,
                                color: Color(0xFF176B3A),
                                size: 70,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                )
              : Container(
                  color: const Color(0xFFE5EDE6),
                  child: const Center(
                    child: Icon(
                      Icons.eco_rounded,
                      color: Color(0xFF176B3A),
                      size: 80,
                    ),
                  ),
                ),
        ),

        // Gradient overlay at top for contrast
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 100,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.45),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Navigation Row (Back & Heart)
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _circularHeaderButton(
                  icon: Icons.arrow_back,
                  onTap: () => Navigator.pop(context),
                ),
                _circularHeaderButton(
                  icon: isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  iconColor: isSaved ? const Color(0xFFEF4444) : Colors.white,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(savedProductsProvider.notifier).toggleWishlist(widget.product);
                  },
                ),
              ],
            ),
          ),
        ),

        // Image Index Pill (e.g. "1/5") at Bottom-Right above curve
        Positioned(
          right: 16,
          bottom: 38,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '${_activeImageIndex + 1}/$totalImages',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _circularHeaderButton({
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.42),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(icon, color: iconColor, size: 20),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // 2. MAIN PRODUCT CARD (Category, Title, Price & Key Details)
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildProductCard() {
    final hasOldPrice = widget.product.oldPrice != null &&
        widget.product.oldPrice! > widget.product.price;
    final hasDiscount = widget.product.discountPercentage.isNotEmpty;
    final isAvailable = widget.product.isAvailable;
    final stockAvailable = widget.product.stockCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Pill: e.g. 🚗 Vehicles, 🏢 Property, 📱 Phone & Tablet, etc.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5EA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _getCategoryIcon(),
                  size: 14,
                  color: const Color(0xFF176B3A),
                ),
                const SizedBox(width: 5),
                Text(
                  widget.product.category,
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF176B3A),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Product Title
          Text(
            widget.product.name,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF1B2420),
              height: 1.22,
            ),
          ),
          const SizedBox(height: 12),

          // Price Row: 1,950 ETB / per unit  2,300 ETB  15% OFF
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '${widget.product.formattedPrice} ETB',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF176B3A),
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                '/ per ${widget.product.effectiveUnit}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF4B5563),
                ),
              ),
              if (hasOldPrice)
                Text(
                  '${widget.product.formattedOldPrice} ETB',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    color: const Color(0xFF9CA3AF),
                    decoration: TextDecoration.lineThrough,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (hasDiscount)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFECEB),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${widget.product.discountPercentage} OFF',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFFDC2626),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Highlights Row (Category Highlights & Stock Availability)
          Row(
            children: [
              // Package / Spec Column
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      _getHighlightIcon(),
                      size: 24,
                      color: const Color(0xFF176B3A),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getHighlightTitle(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF111827),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _getHighlightSubtitle(),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: const Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Vertical Divider
              Container(
                height: 34,
                width: 1,
                color: const Color(0xFFE5E7EB),
                margin: const EdgeInsets.symmetric(horizontal: 10),
              ),

              // Stock Column
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      isAvailable ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      size: 24,
                      color: isAvailable ? const Color(0xFF176B3A) : const Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isAvailable ? 'In Stock' : 'Out of Stock',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          Text(
                            stockAvailable > 0
                                ? '• $stockAvailable available'
                                : (isAvailable ? '• Available to order' : '• Unavailable'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: const Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // 3. CATEGORY DETAILS & SPECIFICATIONS SECTION
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildCategoryDetailsSection() {
    String cleanDescription = widget.product.description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .trim();

    if (cleanDescription.isEmpty) {
      cleanDescription = _getDefaultDescription();
    }

    final specs = _getCategorySpecifications();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFD6EAD7),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Category Icon + Category Section Heading
          Row(
            children: [
              Icon(
                _getCategoryIcon(),
                size: 22,
                color: const Color(0xFF176B3A),
              ),
              const SizedBox(width: 8),
              Text(
                _getCategorySectionHeading(),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF176B3A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Description Paragraph
          Text(
            cleanDescription,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: const Color(0xFF374151),
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),

          // Specifications Grid / Wrap
          if (specs.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: specs.map((spec) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFCCE4CF),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(spec.icon, size: 16, color: const Color(0xFF176B3A)),
                    const SizedBox(width: 7),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          spec.label,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 10,
                            color: const Color(0xFF6B7280),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          spec.value,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // 4. "MANAGED BY MARKETPLACE OPERATIONS ADMIN" CARD
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildAdminCard() {
    final adminName = widget.product.adminName.isNotEmpty
        ? widget.product.adminName
        : 'Marketplace Operations Admin';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E7EB),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Farmer Illustration Avatar
          _buildSellerAvatar(),
          const SizedBox(width: 10),

          // Admin Title
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    'Managed by $adminName',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: const Color(0xFF111827),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.verified_rounded,
                  size: 15,
                  color: Color(0xFF176B3A),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // WhatsApp & Telegram Stacked Buttons
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // WhatsApp
              Material(
                color: const Color(0xFF128C7E),
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  onTap: () => _launchWhatsApp(
                    widget.product.adminWhatsapp,
                    widget.product.name,
                    widget.product.id,
                  ),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.chat_bubble_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'WhatsApp',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // Telegram
              Material(
                color: const Color(0xFF0088CC),
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  onTap: () => _launchTelegram(
                    widget.product.adminTelegram,
                    widget.product.name,
                    widget.product.id,
                  ),
                  borderRadius: BorderRadius.circular(9),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6.5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.send_rounded,
                          size: 13,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Telegram',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSellerAvatar() {
    if (widget.product.categoryType == ProductCategoryType.fruit) {
      return _buildFarmerAvatar();
    }
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5EA),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFD1E8D2),
              width: 1.2,
            ),
          ),
          child: const Center(
            child: Icon(
              Icons.storefront_rounded,
              color: Color(0xFF176B3A),
              size: 24,
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 15,
              color: Color(0xFF16A34A),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFarmerAvatar() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5EA),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFD1E8D2),
              width: 1.2,
            ),
          ),
          child: ClipOval(
            child: CustomPaint(
              painter: _FarmerAvatarPainter(),
            ),
          ),
        ),
        Positioned(
          right: -2,
          bottom: -2,
          child: Container(
            padding: const EdgeInsets.all(1.5),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_rounded,
              size: 15,
              color: Color(0xFF16A34A),
            ),
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // 5. "MORE FROM THIS SELLER" SECTION (Horizontal Product Cards)
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildMoreFromSellerSection() {
    return Consumer(
      builder: (context, ref, child) {
        final productsAsync = ref.watch(productsProvider);

        return productsAsync.when(
          loading: () => const SizedBox(
            height: 180,
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF176B3A)),
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (allProducts) {
            // Products from same category or fallback to top products
            var related = allProducts
                .where((p) => p.category.toLowerCase() == widget.product.category.toLowerCase() && p.id != widget.product.id)
                .take(8)
                .toList();

            if (related.isEmpty) {
              related = allProducts
                  .where((p) => p.id != widget.product.id)
                  .take(6)
                  .toList();
            }

            if (related.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'More from this Seller',
                        style: GoogleFonts.plusJakartaSans(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                          color: const Color(0xFF111827),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          'See all →',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            color: const Color(0xFF176B3A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Horizontal Carousel
                SizedBox(
                  height: 182,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: related.length,
                    itemBuilder: (context, index) {
                      final item = related[index];
                      final isRelatedSaved = ref
                          .watch(savedProductsProvider)
                          .any((p) => p.id == item.id);

                      return GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(product: item),
                          ),
                        ),
                        child: Container(
                          width: 136,
                          margin: const EdgeInsets.only(right: 12, bottom: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFE5E7EB),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.02),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Image with Wishlist Badge
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(15),
                                    ),
                                    child: SizedBox(
                                      height: 108,
                                      width: double.infinity,
                                      child: item.image.isNotEmpty
                                          ? ImageHelper.buildNetworkImage(
                                              imageUrl: item.image,
                                              fit: BoxFit.cover,
                                              cacheWidth: 350,
                                              placeholder: Container(
                                                color: const Color(0xFFF1F5F1),
                                                child: const Center(
                                                  child: SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child: CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Color(0xFF176B3A),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              errorWidget: Container(
                                                color: const Color(0xFFF1F5F1),
                                                child: const Icon(
                                                  Icons.eco_rounded,
                                                  color: Color(0xFF176B3A),
                                                ),
                                              ),
                                            )
                                          : Container(
                                              color: const Color(0xFFF1F5F1),
                                              child: const Icon(
                                                Icons.eco_rounded,
                                                color: Color(0xFF176B3A),
                                              ),
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: GestureDetector(
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        ref.read(savedProductsProvider.notifier).toggleWishlist(item);
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(4.5),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(alpha: 0.28),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          isRelatedSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                          size: 14,
                                          color: isRelatedSaved ? Colors.red : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              // Text Details
                              Padding(
                                padding: const EdgeInsets.fromLTRB(8, 7, 8, 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                        color: const Color(0xFF111827),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.formattedPrice} ETB',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 12.5,
                                        color: const Color(0xFF176B3A),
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

  // ══════════════════════════════════════════════════════════════════════
  // 6. BOTTOM ACTION BAR (Favorite, Share & Contact Seller)
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildBottomActionBar(BuildContext context, bool isSaved) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        MediaQuery.of(context).padding.bottom + 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(
          top: BorderSide(color: Color(0xFFE5E7EB), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Wishlist Button
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              ref.read(savedProductsProvider.notifier).toggleWishlist(widget.product);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isSaved ? 'Removed from saved' : 'Added to saved items',
                  ),
                  duration: const Duration(seconds: 1),
                  backgroundColor: const Color(0xFF176B3A),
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
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFE2EBE3),
                  width: 1.2,
                ),
              ),
              child: Icon(
                isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isSaved ? Colors.red.shade500 : const Color(0xFF176B3A),
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Share Button
          GestureDetector(
            onTap: _handleShareProduct,
            child: Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFFE2EBE3),
                  width: 1.2,
                ),
              ),
              child: const Icon(
                Icons.share_outlined,
                color: Color(0xFF176B3A),
                size: 21,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Primary "Contact Seller" Button
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isStartingChat ? null : () => _handleMessageMerchant(ref),
                icon: _isStartingChat
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: Colors.white,
                        size: 19,
                      ),
                label: Text(
                  _isStartingChat ? 'Connecting...' : 'Contact Seller',
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontSize: 14,
                    letterSpacing: 0.2,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176B3A),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════
// 7. CUSTOM FARMER AVATAR PAINTER
// ══════════════════════════════════════════════════════════════════════
class _FarmerAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background circle (soft mint)
    final bgPaint = Paint()..color = const Color(0xFFEAF5EA);
    canvas.drawCircle(Offset(w / 2, h / 2), w / 2, bgPaint);

    // Body / Overalls
    final overallsPaint = Paint()..color = const Color(0xFF1E7E34);
    final shirtPaint = Paint()..color = Colors.white;

    // White shirt base
    final shirtPath = Path()
      ..moveTo(w * 0.15, h)
      ..lineTo(w * 0.28, h * 0.68)
      ..lineTo(w * 0.72, h * 0.68)
      ..lineTo(w * 0.85, h)
      ..close();
    canvas.drawPath(shirtPath, shirtPaint);

    // Green overalls bib
    final bibPath = Path()
      ..moveTo(w * 0.30, h)
      ..lineTo(w * 0.32, h * 0.74)
      ..lineTo(w * 0.68, h * 0.74)
      ..lineTo(w * 0.70, h)
      ..close();
    canvas.drawPath(bibPath, overallsPaint);

    // Overalls straps
    final strapPaint = Paint()
      ..color = const Color(0xFF176B3A)
      ..strokeWidth = w * 0.08
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.34, h), Offset(w * 0.34, h * 0.72), strapPaint);
    canvas.drawLine(Offset(w * 0.66, h), Offset(w * 0.66, h * 0.72), strapPaint);

    // Neck
    final skinPaint = Paint()..color = const Color(0xFFF6CEAC);
    canvas.drawRect(
      Rect.fromCenter(center: Offset(w / 2, h * 0.66), width: w * 0.24, height: h * 0.14),
      skinPaint,
    );

    // Head / Face
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.52), width: w * 0.44, height: h * 0.36),
      skinPaint,
    );

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF261D16);
    canvas.drawCircle(Offset(w * 0.42, h * 0.49), w * 0.032, eyePaint);
    canvas.drawCircle(Offset(w * 0.58, h * 0.49), w * 0.032, eyePaint);

    // Mustache
    final mustachePaint = Paint()
      ..color = const Color(0xFF4A2A14)
      ..strokeWidth = w * 0.06
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final mustachePath = Path()
      ..moveTo(w * 0.36, h * 0.58)
      ..quadraticBezierTo(w * 0.50, h * 0.54, w * 0.64, h * 0.58);
    canvas.drawPath(mustachePath, mustachePaint);

    // Straw Hat Brim (curved wide yellow oval)
    final hatBrimPaint = Paint()..color = const Color(0xFFE5C158);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.36), width: w * 0.86, height: h * 0.22),
      hatBrimPaint,
    );

    // Straw Hat Crown
    final crownPath = Path()
      ..moveTo(w * 0.26, h * 0.36)
      ..quadraticBezierTo(w * 0.28, h * 0.16, w * 0.50, h * 0.16)
      ..quadraticBezierTo(w * 0.72, h * 0.16, w * 0.74, h * 0.36)
      ..close();
    canvas.drawPath(crownPath, hatBrimPaint);

    // Hat Band (brown ribbon)
    final bandPaint = Paint()
      ..color = const Color(0xFF8D5B28)
      ..strokeWidth = h * 0.05
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.28, h * 0.34), Offset(w * 0.72, h * 0.34), bandPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class _SpecItem {
  final String label;
  final String value;
  final IconData icon;

  const _SpecItem({
    required this.label,
    required this.value,
    required this.icon,
  });
}
