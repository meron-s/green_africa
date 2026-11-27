import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/data/home_repository.dart';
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
  final ScrollController _scrollController = ScrollController();
  int _activeImageIndex = 0;
  bool _isStartingChat = false;
  late Product _currentProduct;

  Product get _product => _currentProduct;

  @override
  void initState() {
    super.initState();
    _currentProduct = widget.product;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshProductDetails();
    });
  }

  @override
  void didUpdateWidget(ProductDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.product.id != widget.product.id) {
      _currentProduct = widget.product;
      _refreshProductDetails();
    } else if (oldWidget.product != widget.product) {
      _currentProduct = widget.product;
    }
  }

  Future<void> _refreshProductDetails() async {
    try {
      final repository = ref.read(homeRepositoryProvider);
      final fresh = await repository.fetchProduct(_product.id);
      if (mounted) {
        setState(() {
          _currentProduct = fresh;
        });
      }
    } catch (_) {
      // Keep displaying current product if offline
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<String> get _galleryImages {
    final list = _product.images;
    if (list.isNotEmpty) return list;
    if (_product.image.isNotEmpty) return [_product.image];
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
    final name = _product.name;
    final price = _product.formattedPrice;
    final text = "Check out $name ($price ETB) on Green Africa Farm Marketplace!";
    try {
      // ignore: deprecated_member_use
      await Share.share(text, subject: name);
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n?.linkCopied ?? 'Product link copied to clipboard!'),
            backgroundColor: const Color(0xFF176B3A),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _handleMessageMerchant(WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final isLoggedIn = await TokenService.hasToken();

    if (!mounted) return;
    if (!isLoggedIn) {
      _showLoginRequiredDialog(context);
      return;
    }

    setState(() => _isStartingChat = true);

    try {
      final targetMerchantId = _product.merchantId.isNotEmpty
          ? _product.merchantId
          : '0ed7e4a4-7abe-457b-b840-69008542dae7';

      final myUserId = await TokenService.getUserId();
      if (myUserId != null && myUserId == targetMerchantId) {
        throw Exception(l10n?.managingThisProduct ?? 'You are managing this product');
      }

      final thread = await ref.read(newChatServiceProvider).startProductChat(
        productId: _product.id,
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
              productTitle: _product.name,
              merchantName: thread.otherUserName,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n?.couldNotStartChat ?? 'Could not initiate chat with Marketplace Admin'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isStartingChat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n?.errorWithMessage(e.toString()) ?? 'Error: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  void _showLoginRequiredDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
              l10n?.signIn ?? 'Sign In',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                color: const Color(0xFF1B1B1B),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n?.signInToAccess ??
                  'Sign in to access your account, orders, and addresses.',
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
                  (l10n?.login ?? 'Login').toUpperCase(),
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
                l10n?.cancel ?? 'Cancel',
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
    switch (_product.categoryType) {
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
    switch (_product.categoryType) {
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

  String _getHighlightTitle(AppLocalizations? l10n) {
    final attrs = _product.attributes;
    switch (_product.categoryType) {
      case ProductCategoryType.vehicle:
        final year = attrs['year']?.toString();
        final transmission = attrs['transmission']?.toString();
        if (year != null && year.isNotEmpty && transmission != null && transmission.isNotEmpty) {
          return '$year • $transmission';
        }
        if (transmission != null && transmission.isNotEmpty) return transmission;
        if (year != null && year.isNotEmpty) return l10n?.yearModel(year) ?? '$year Model';
        return attrs['condition']?.toString() ?? (l10n?.verifiedVehicle ?? 'Verified Vehicle');

      case ProductCategoryType.property:
        final propType = attrs['propertyType']?.toString() ?? (l10n?.realEstate ?? 'Real Estate');
        final bedrooms = attrs['bedrooms']?.toString();
        if (bedrooms != null && bedrooms.isNotEmpty) {
          return '$propType • ${l10n?.bedsCount(bedrooms) ?? '$bedrooms Beds'}';
        }
        return propType;

      case ProductCategoryType.phone:
        final storage = attrs['storage']?.toString();
        final ram = attrs['ram']?.toString();
        if (storage != null && storage.isNotEmpty && ram != null && ram.isNotEmpty) {
          return '$storage / $ram RAM';
        }
        if (storage != null && storage.isNotEmpty) return storage;
        return attrs['brand']?.toString() ?? (l10n?.mobileDevice ?? 'Mobile Device');

      case ProductCategoryType.electronics:
        final brand = attrs['brand']?.toString();
        final model = attrs['model']?.toString();
        if (brand != null && brand.isNotEmpty && model != null && model.isNotEmpty) {
          return '$brand $model';
        }
        if (brand != null && brand.isNotEmpty) return brand;
        return l10n?.electronicsTech ?? 'Electronics & Tech';

      case ProductCategoryType.furniture:
        final material = attrs['material']?.toString();
        final type = attrs['type']?.toString();
        if (material != null && material.isNotEmpty) return material;
        if (type != null && type.isNotEmpty) return type;
        return l10n?.furnitureLiving ?? 'Furniture & Living';

      case ProductCategoryType.fruit:
        final packaging = attrs['packaging']?.toString();
        if (packaging != null && packaging.isNotEmpty) return packaging;
        final nameLower = _product.name.toLowerCase();
        if (nameLower.contains('strawberr')) return '10 Punnets';
        if (_product.unit.isNotEmpty && _product.unit.toLowerCase() != 'kg') {
          return '1 ${_product.unit.toUpperCase()} Pack';
        }
        return l10n?.freshHarvestPack ?? 'Fresh Harvest Pack';

      default:
        return l10n?.verifiedListing ?? 'Verified Listing';
    }
  }

  String _getHighlightSubtitle(AppLocalizations? l10n) {
    final attrs = _product.attributes;
    switch (_product.categoryType) {
      case ProductCategoryType.vehicle:
        final mileage = attrs['mileage']?.toString();
        final fuel = attrs['fuelType']?.toString();
        if (mileage != null && mileage.isNotEmpty && fuel != null && fuel.isNotEmpty) {
          return '$mileage • $fuel';
        }
        if (mileage != null && mileage.isNotEmpty) return mileage;
        if (fuel != null && fuel.isNotEmpty) return fuel;
        return attrs['condition']?.toString() ?? (l10n?.inspectedReady ?? 'Inspected & Ready');

      case ProductCategoryType.property:
        final area = attrs['area']?.toString();
        final loc = attrs['location']?.toString();
        if (area != null && area.isNotEmpty) return area;
        if (loc != null && loc.isNotEmpty) return loc;
        return l10n?.primeLocation ?? 'Prime Location';

      case ProductCategoryType.phone:
        final cond = attrs['condition']?.toString();
        final battery = attrs['batteryHealth']?.toString();
        if (battery != null && battery.isNotEmpty) {
          final battLabel = l10n?.batteryLabel(battery) ?? 'Battery $battery';
          return cond != null ? '$cond • $battLabel' : battLabel;
        }
        return cond ?? (l10n?.originalTested ?? 'Original Tested');

      case ProductCategoryType.electronics:
        final warranty = attrs['warranty']?.toString();
        final cond = attrs['condition']?.toString();
        if (warranty != null && warranty.isNotEmpty) {
          return cond != null ? '$cond • $warranty' : warranty;
        }
        return cond ?? (l10n?.qualityTested ?? 'Quality Tested');

      case ProductCategoryType.furniture:
        final dims = attrs['dimensions']?.toString();
        final cond = attrs['condition']?.toString();
        if (dims != null && dims.isNotEmpty) return dims;
        return cond ?? (l10n?.qualityCraftsmanship ?? 'Quality Craftsmanship');

      case ProductCategoryType.fruit:
        final weight = attrs['weight']?.toString();
        if (weight != null && weight.isNotEmpty) {
          return l10n?.netWeightBracket(weight) ?? '($weight net weight)';
        }
        final unit = _product.effectiveUnit;
        return l10n?.oneUnitNetWeight(unit) ?? '(1 $unit net weight)';

      default:
        return l10n?.readyForDelivery ?? 'Ready for delivery';
    }
  }

  String _getCategorySectionHeading(AppLocalizations? l10n) {
    switch (_product.categoryType) {
      case ProductCategoryType.vehicle:
        return l10n?.vehicleDetails ?? 'Vehicle Details';
      case ProductCategoryType.property:
        return l10n?.propertyDetails ?? 'Property Details';
      case ProductCategoryType.phone:
        return l10n?.deviceSpecifications ?? 'Device Specifications';
      case ProductCategoryType.electronics:
        return l10n?.technicalSpecifications ?? 'Technical Specifications';
      case ProductCategoryType.furniture:
        return l10n?.furnitureApplianceDetails ?? 'Furniture & Appliance Details';
      case ProductCategoryType.fruit:
        return l10n?.aboutThisFruit ?? 'About this Fruit';
      default:
        return l10n?.productDetails ?? 'Product Details';
    }
  }

  String _getDefaultDescription(AppLocalizations? l10n) {
    switch (_product.categoryType) {
      case ProductCategoryType.vehicle:
        return l10n?.defaultVehicleDesc ??
            "Authentic, inspected vehicle in verified condition. Fully documented, maintained, and ready for immediate ownership transfer.";
      case ProductCategoryType.property:
        return l10n?.defaultPropertyDesc ??
            "Prime property listing verified on Green Africa Farm marketplace. Inquire directly for scheduled viewings and deed documentation.";
      case ProductCategoryType.phone:
        return l10n?.defaultPhoneDesc ??
            "Authentic and thoroughly inspected mobile device. Unlocked, verified hardware components, and backed by seller warranty.";
      case ProductCategoryType.electronics:
        return l10n?.defaultElectronicsDesc ??
            "Tested electronic equipment in optimal working order, supplied with standard components and verified condition.";
      case ProductCategoryType.furniture:
        return l10n?.defaultFurnitureDesc ??
            "High-grade furniture crafted for elegance, comfort, and durability to enhance residential or office interiors.";
      case ProductCategoryType.fruit:
        return l10n?.defaultFruitDesc(_product.name.toLowerCase()) ??
            "Handpicked sweet and fresh ${_product.name.toLowerCase()} packaged under optimal temperature control for peak quality and flavor.";
      default:
        return l10n?.defaultProductDesc ??
            "Quality marketplace product inspected and verified for authenticity.";
    }
  }

  List<_SpecItem> _getCategorySpecifications(AppLocalizations? l10n) {
    final attrs = _product.attributes;
    final type = _product.categoryType;
    final List<_SpecItem> specs = [];

    void addIfPresent(String label, dynamic value, IconData icon, {bool isFullWidth = false}) {
      if (value != null && value.toString().trim().isNotEmpty) {
        specs.add(_SpecItem(
          label: label,
          value: value.toString().trim(),
          icon: icon,
          isFullWidth: isFullWidth,
        ));
      }
    }

    switch (type) {
      case ProductCategoryType.vehicle:
        addIfPresent(l10n?.specBrand ?? 'Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent(l10n?.specModel ?? 'Model', attrs['model'], Icons.directions_car_rounded);
        addIfPresent(l10n?.specYear ?? 'Year', attrs['year'], Icons.calendar_today_rounded);
        addIfPresent(l10n?.specMileage ?? 'Mileage', attrs['mileage'], Icons.speed_rounded);
        addIfPresent(l10n?.specFuelType ?? 'Fuel Type', attrs['fuelType'], Icons.local_gas_station_rounded);
        addIfPresent(l10n?.specTransmission ?? 'Transmission', attrs['transmission'], Icons.settings_rounded);
        addIfPresent(l10n?.specEngine ?? 'Engine', attrs['engine'], Icons.engineering_rounded);
        addIfPresent(l10n?.specCondition ?? 'Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent(l10n?.specLocation ?? 'Location', attrs['location'], Icons.location_on_outlined, isFullWidth: true);
        addIfPresent(l10n?.specifications ?? 'Specifications', attrs['techSpecs'] ?? attrs['specs'] ?? attrs['specifications'], Icons.tune_rounded, isFullWidth: true);
        addIfPresent(l10n?.specFeatures ?? 'Features', attrs['features'], Icons.stars_rounded, isFullWidth: true);
        addIfPresent(l10n?.specLegalDetails ?? 'Legal Details', attrs['legalDetails'] ?? attrs['ownership'], Icons.gavel_rounded, isFullWidth: true);
        addIfPresent(l10n?.specWarranty ?? 'Warranty', attrs['warranty'], Icons.shield_outlined);
        break;

      case ProductCategoryType.property:
        addIfPresent(l10n?.specPropertyType ?? 'Property Type', attrs['propertyType'], Icons.apartment_rounded);
        addIfPresent(l10n?.specLocation ?? 'Location', attrs['location'], Icons.location_on_outlined, isFullWidth: true);
        addIfPresent(l10n?.specAreaSize ?? 'Area / Size', attrs['area'], Icons.square_foot_rounded);
        addIfPresent(l10n?.specBedrooms ?? 'Bedrooms', attrs['bedrooms'], Icons.bed_rounded);
        addIfPresent(l10n?.specBathrooms ?? 'Bathrooms', attrs['bathrooms'], Icons.bathtub_rounded);
        addIfPresent(l10n?.specFeatures ?? 'Features', attrs['features'], Icons.stars_rounded, isFullWidth: true);
        addIfPresent(l10n?.specLegalDetails ?? 'Legal Details', attrs['legalDetails'] ?? attrs['ownership'], Icons.gavel_rounded, isFullWidth: true);
        break;

      case ProductCategoryType.phone:
        addIfPresent(l10n?.specBrand ?? 'Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent(l10n?.specModel ?? 'Model', attrs['model'], Icons.smartphone_rounded);
        addIfPresent(l10n?.specStorage ?? 'Storage', attrs['storage'], Icons.sd_storage_rounded);
        addIfPresent(l10n?.specRam ?? 'RAM', attrs['ram'], Icons.memory_rounded);
        addIfPresent(l10n?.specCondition ?? 'Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent(l10n?.specBatteryHealth ?? 'Battery Health', attrs['batteryHealth'], Icons.battery_charging_full_rounded);
        addIfPresent(l10n?.specifications ?? 'Specifications', attrs['techSpecs'] ?? attrs['specs'] ?? attrs['specifications'], Icons.tune_rounded, isFullWidth: true);
        addIfPresent(l10n?.specFeatures ?? 'Features', attrs['features'], Icons.stars_rounded, isFullWidth: true);
        addIfPresent(l10n?.specWarranty ?? 'Warranty', attrs['warranty'], Icons.shield_outlined);
        break;

      case ProductCategoryType.electronics:
        addIfPresent(l10n?.specBrand ?? 'Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent(l10n?.specModel ?? 'Model', attrs['model'], Icons.devices_rounded);
        addIfPresent(l10n?.specCondition ?? 'Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent(l10n?.specWarranty ?? 'Warranty', attrs['warranty'], Icons.shield_outlined);
        addIfPresent(l10n?.specifications ?? 'Specifications', attrs['techSpecs'] ?? attrs['specs'] ?? attrs['specifications'], Icons.tune_rounded, isFullWidth: true);
        addIfPresent(l10n?.specFeatures ?? 'Features', attrs['features'], Icons.stars_rounded, isFullWidth: true);
        break;

      case ProductCategoryType.furniture:
        addIfPresent(l10n?.specType ?? 'Type', attrs['type'], Icons.category_rounded);
        addIfPresent(l10n?.specBrand ?? 'Brand', attrs['brand'], Icons.branding_watermark_rounded);
        addIfPresent(l10n?.specMaterial ?? 'Material', attrs['material'], Icons.texture_rounded);
        addIfPresent(l10n?.specDimensions ?? 'Dimensions', attrs['dimensions'], Icons.straighten_rounded, isFullWidth: true);
        addIfPresent(l10n?.specCondition ?? 'Condition', attrs['condition'], Icons.verified_outlined);
        addIfPresent(l10n?.specFeatures ?? 'Features', attrs['features'], Icons.stars_rounded, isFullWidth: true);
        addIfPresent(l10n?.specLocation ?? 'Location', attrs['location'], Icons.location_on_outlined, isFullWidth: true);
        break;

      case ProductCategoryType.fruit:
        addIfPresent(l10n?.specFreshness ?? 'Freshness', attrs['freshness'] ?? (l10n?.freshHarvest ?? 'Fresh Harvest'), Icons.eco_rounded);
        addIfPresent(l10n?.specHarvestDate ?? 'Harvest Date', attrs['harvestDate'], Icons.calendar_month_outlined);
        addIfPresent(l10n?.specOrigin ?? 'Origin', attrs['origin'] ?? 'Ethiopia', Icons.location_on_outlined);
        addIfPresent(l10n?.specPackaging ?? 'Packaging', attrs['packaging'], Icons.inventory_2_rounded);
        addIfPresent(l10n?.specWeightUnit ?? 'Weight / Unit', attrs['weight'] ?? _product.effectiveUnit, Icons.scale_rounded);
        addIfPresent(l10n?.specStorageInstructions ?? 'Storage Instructions', attrs['storageInstructions'] ?? attrs['storage'], Icons.inventory_rounded, isFullWidth: true);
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
      'propertyType', 'area', 'bedrooms', 'bathrooms', 'features', 'ownership', 'legalDetails',
      'storage', 'ram', 'batteryHealth', 'warranty', 'techSpecs', 'specs', 'specifications', 'type', 'material', 'dimensions',
      'freshness', 'harvestDate', 'origin', 'packaging', 'weight', 'storageInstructions'
    };
    attrs.forEach((key, val) {
      if (!knownKeys.contains(key) && val != null && val.toString().trim().isNotEmpty) {
        final formattedKey = key.replaceAll('_', ' ').split(' ').map((s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '').join(' ');
        specs.add(_SpecItem(
          label: formattedKey,
          value: val.toString().trim(),
          icon: Icons.tune_rounded,
        ));
      }
    });

    return specs;
  }

  @override
  Widget build(BuildContext context) {
    final savedProducts = ref.watch(savedProductsProvider);
    final isSaved = savedProducts.any((p) => p.id == _product.id);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF7FAF7),
        extendBodyBehindAppBar: true,
        primary: false,
        body: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: RefreshIndicator(
            color: const Color(0xFF176B3A),
            onRefresh: _refreshProductDetails,
            child: SingleChildScrollView(
              controller: _scrollController,
              primary: false,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImageHeader(context, isSaved),
                  _buildProductCard(),
                  _buildCategoryDetailsSection(),
                  _buildAdminCard(),
                  _buildMoreFromSellerSection(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: _buildBottomActionBar(context, isSaved),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // 1. IMAGE HEADER & CAROUSEL (Top Area with Back, Heart, and 1/5 Pill)
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildImageHeader(BuildContext context, bool isSaved) {
    final gallery = _galleryImages;
    final totalImages = gallery.isNotEmpty ? gallery.length : 1;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final topPadding = MediaQuery.paddingOf(context).top;
    final imageHeight = (screenHeight * 0.38).clamp(280.0, 390.0);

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
                        tag: index == 0 ? (widget.heroTag ?? _product.id) : '${_product.id}_$index',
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

        // Gradient overlay at top for contrast behind back/heart buttons
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: topPadding > 0 ? topPadding + 64 : 80,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.50),
                  Colors.black.withValues(alpha: 0.20),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
        ),

        // Navigation Row (Back & Heart Buttons anchored right below status bar)
        Positioned(
          top: topPadding > 0 ? topPadding + 6 : 14,
          left: 16,
          right: 16,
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
                  ref.read(savedProductsProvider.notifier).toggleWishlist(_product);
                },
              ),
            ],
          ),
        ),

        // Image Index Pill (e.g. "1/5") at Bottom-Right above curve
        Positioned(
          right: 16,
          bottom: 36,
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

        // Smooth Bottom White Curve Transition Over Image
        Positioned(
          left: 0,
          right: 0,
          bottom: -1,
          child: Container(
            height: 28,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
    final l10n = AppLocalizations.of(context);
    final hasOldPrice = _product.oldPrice != null &&
        _product.oldPrice! > _product.price;
    final hasDiscount = _product.discountPercentage.isNotEmpty;
    final isAvailable = _product.isAvailable;
    final stockAvailable = _product.stockCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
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
                  context.trCategory(_product.category),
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
            _product.name,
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
                '${_product.formattedPrice} ETB',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF176B3A),
                  letterSpacing: -0.3,
                ),
              ),
              Text(
                l10n?.perUnit(_product.effectiveUnit) ?? '/ per ${_product.effectiveUnit}',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF4B5563),
                ),
              ),
              if (hasOldPrice)
                Text(
                  '${_product.formattedOldPrice} ETB',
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
                    l10n?.discountOff(_product.discountPercentage) ??
                        '${_product.discountPercentage} OFF',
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
                            _getHighlightTitle(l10n),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF111827),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _getHighlightSubtitle(l10n),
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
                            isAvailable
                                ? (l10n?.inStock ?? 'In Stock')
                                : (l10n?.outOfStock ?? 'Out of Stock'),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF111827),
                            ),
                          ),
                          Text(
                            stockAvailable > 0
                                ? (l10n?.nAvailable(stockAvailable) ?? '• $stockAvailable available')
                                : (isAvailable
                                    ? (l10n?.availableToOrder ?? '• Available to order')
                                    : (l10n?.unavailable ?? '• Unavailable')),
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
    final l10n = AppLocalizations.of(context);
    String cleanDescription = _product.description
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .trim();

    if (cleanDescription.isEmpty) {
      cleanDescription = _getDefaultDescription(l10n);
    }

    final specs = _getCategorySpecifications(l10n);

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
              Expanded(
                child: Text(
                  _getCategorySectionHeading(l10n),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF176B3A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Description Paragraph
          Text(
            cleanDescription,
            softWrap: true,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              color: const Color(0xFF374151),
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
          ),

          // Specifications Grid / Wrap (Fully Responsive across all categories)
          if (specs.isNotEmpty) ...[
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, constraints) {
                final availableWidth = constraints.maxWidth;
                final bool isSingleColumn = availableWidth < 260;
                const double spacing = 8.0;
                final double halfWidth = (availableWidth - spacing) / 2;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  children: specs.map((spec) {
                    final bool isFull = isSingleColumn || spec.shouldSpanFullWidth;
                    final double cardWidth = isFull ? availableWidth : halfWidth;

                    return _buildSpecificationCard(spec, width: cardWidth);
                  }).toList(),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  /// Ensures very long unbroken strings (e.g., long serial numbers, VINs, or URLs)
  /// can wrap naturally without overflowing card boundaries by inserting zero-width spaces.
  String _wrapSafeText(String text) {
    if (text.isEmpty) return text;
    return text.split(' ').map((word) {
      if (word.length > 18 && !word.contains('\u200B')) {
        final buffer = StringBuffer();
        for (int i = 0; i < word.length; i++) {
          buffer.write(word[i]);
          if ((i + 1) % 15 == 0 && i + 1 < word.length) {
            buffer.write('\u200B');
          }
        }
        return buffer.toString();
      }
      return word;
    }).join(' ');
  }

  /// Reusable specification card component across ALL categories.
  /// Dynamically wraps long content onto multiple lines, auto-expands card height,
  /// and guarantees 0 horizontal overflow or clipping.
  Widget _buildSpecificationCard(_SpecItem spec, {required double width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8.5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFCCE4CF),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1.5),
            child: Icon(
              spec.icon,
              size: 16,
              color: const Color(0xFF176B3A),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  spec.label,
                  softWrap: true,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    color: const Color(0xFF6B7280),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _wrapSafeText(spec.value),
                  softWrap: true,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF111827),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════
  // 4. QUICK CONTACT CARD (WhatsApp & Telegram)
  // ══════════════════════════════════════════════════════════════════════
  Widget _buildAdminCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
        children: [
          // WhatsApp Button
          Expanded(
            child: Material(
              color: const Color(0xFF128C7E),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => _launchWhatsApp(
                  _product.adminWhatsapp,
                  _product.name,
                  _product.id,
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.chat_bubble_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'WhatsApp',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Telegram Button
          Expanded(
            child: Material(
              color: const Color(0xFF0088CC),
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => _launchTelegram(
                  _product.adminTelegram,
                  _product.name,
                  _product.id,
                ),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.send_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Telegram',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
                .where((p) => p.category.toLowerCase() == _product.category.toLowerCase() && p.id != _product.id)
                .take(8)
                .toList();

            if (related.isEmpty) {
              related = allProducts
                  .where((p) => p.id != _product.id)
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
                      Expanded(
                        child: Text(
                          AppLocalizations.of(context)?.moreFromThisSeller ??
                              'More from this Seller',
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                            color: const Color(0xFF111827),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Text(
                          '${AppLocalizations.of(context)?.seeAll ?? 'See all'} →',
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
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        10,
        16,
        bottomPadding > 0 ? bottomPadding + 6 : 12,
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
              ref.read(savedProductsProvider.notifier).toggleWishlist(_product);
              final l10n = AppLocalizations.of(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isSaved
                        ? (l10n?.removedFromSaved ?? 'Removed from saved')
                        : (l10n?.addedToSaved ?? 'Added to saved items'),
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
                  _isStartingChat
                      ? (AppLocalizations.of(context)?.connecting ?? 'Connecting...')
                      : (AppLocalizations.of(context)?.contactSeller ?? 'Contact Seller'),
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

class _SpecItem {
  final String label;
  final String value;
  final IconData icon;
  final bool isFullWidth;

  const _SpecItem({
    required this.label,
    required this.value,
    required this.icon,
    this.isFullWidth = false,
  });

  /// Dynamically determines if this specification should take the full container width
  /// to provide ample room for multi-line details without horizontal truncation or overflow.
  bool get shouldSpanFullWidth {
    if (isFullWidth) return true;
    if (value.length > 22) return true;
    if (value.contains('\n') || value.contains(',')) return true;
    final l = label.toLowerCase();
    if (l.contains('feature') ||
        l.contains('legal') ||
        l.contains('location') ||
        l.contains('spec') ||
        l.contains('dimension') ||
        l.contains('description') ||
        l.contains('instruction') ||
        l.contains('warranty') ||
        l.contains('address')) {
      return true;
    }
    return false;
  }
}
