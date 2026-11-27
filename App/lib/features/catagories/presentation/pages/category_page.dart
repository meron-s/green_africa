import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/core/utils/catalog_subcategory_filter.dart';
import 'package:ecommerce_app_1/core/utils/product_list_filters.dart';
import 'package:ecommerce_app_1/core/widgets/language_toggle_button.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_price_filter.dart';
import 'package:ecommerce_app_1/core/widgets/sliding_marketplace_bottom_nav.dart';
import 'package:ecommerce_app_1/features/cart/presentation/screens/cart_gatekeeper_screen.dart';
import 'package:ecommerce_app_1/features/cart/presentation/providers/cart_provider.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/category_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/price_range_filter_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

import '../widgets/category_product_card.dart';
import '../widgets/category_product_skeleton.dart';
import 'package:ecommerce_app_1/features/search/presentation/screens/search_screen.dart';

class _ApprovedCategoryTile {
  final String title;
  final String asset;
  final List<String> defaultSubcategories;

  const _ApprovedCategoryTile({
    required this.title,
    required this.asset,
    required this.defaultSubcategories,
  });
}

const List<_ApprovedCategoryTile> _approvedCategoryTiles = [
  _ApprovedCategoryTile(
    title: 'Vehicles',
    asset: 'assets/images/categories/cat_vehicles.png',
    defaultSubcategories: [
      'Motorcycles',
      'Commercial Vehicles',
      'Cars',
      'Trucks & Tippers',
      'Parts & Batteries',
    ],
  ),
  _ApprovedCategoryTile(
    title: 'Property',
    asset: 'assets/images/categories/cat_property.png',
    defaultSubcategories: [
      'Warehouses',
      'Commercial Buildings',
      'Land & Plots',
      'Storage Facilities',
      'Residential',
    ],
  ),
  _ApprovedCategoryTile(
    title: 'Phones & Tablets',
    asset: 'assets/images/categories/cat_phones.png',
    defaultSubcategories: [
      'Smartphones 5G',
      'Tablets & iPads',
      'Smartwatches',
      'Accessories & Cables',
    ],
  ),
  _ApprovedCategoryTile(
    title: 'Electronics',
    asset: 'assets/images/categories/cat_electronics.png',
    defaultSubcategories: [
      'Laptops & Computers',
      'Solar & Energy Systems',
      'Audio & Headphones',
      'Drones & Sensors',
      'Smart Appliances',
    ],
  ),
  _ApprovedCategoryTile(
    title: 'Home, Furniture & Appliances',
    asset: 'assets/images/categories/cat_furniture.png',
    defaultSubcategories: [
      'Living Room Sofas',
      'Mattresses & Beds',
      'Shelves & Storage',
      'Kitchen Appliances',
      'Dining Furniture',
    ],
  ),
  _ApprovedCategoryTile(
    title: 'Fruits',
    asset: 'assets/images/categories/cat_fruits.png',
    defaultSubcategories: [
      'Fresh Oranges',
      'Sweet Peaches',
      'Apples & Pears',
      'Citrus Crates',
      'Tropical Fruits',
    ],
  ),
];

class CategoryPage extends ConsumerStatefulWidget {
  const CategoryPage({super.key});

  @override
  ConsumerState<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends ConsumerState<CategoryPage> {
  late final ScrollController _scrollController;
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  int _visibleCount = 10;
  bool _isLoadingMore = false;
  bool _isSwitching = false;
  int _currentTotal = 0;

  String? _lastCategory;
  String? _lastSubcategory;
  String _lastFilter = marketplaceProductSortDefault;
  String _lastSearch = '';
  String? _lastPriceBucket;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController(text: ref.read(searchQueryProvider));
    _searchFocusNode = FocusNode();
    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    reportScrollPositionForBottomNav(ref, _scrollController.position);

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    if (maxScroll - currentScroll <= 260 &&
        !_isLoadingMore &&
        _visibleCount < _currentTotal) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _visibleCount >= _currentTotal) return;
    setState(() => _isLoadingMore = true);
    await Future.delayed(const Duration(milliseconds: 240));
    if (mounted) {
      setState(() {
        _visibleCount += 10;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _refreshCategoryPage() async {
    setState(() => _visibleCount = 10);
    ref.invalidate(categoriesProvider);
    ref.invalidate(subcategoriesProvider);
    await Future.wait([
      ref.read(productsProvider.notifier).refresh(),
      ref.read(categoriesProvider.future),
      ref.read(subcategoriesProvider.future),
    ]);
  }

  void _triggerCategorySwitch() {
    if (_isSwitching) return;
    setState(() {
      _isSwitching = true;
      _visibleCount = 10;
    });
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() => _isSwitching = false);
      }
    });
  }

  bool _productBelongsToCategory(Product product, String categoryTitle) {
    final cat = categoryTitle.toLowerCase().trim();
    final pCat = product.category.toLowerCase().trim();
    final pSub = product.subcategory.toLowerCase().trim();
    final pName = product.name.toLowerCase().trim();

    if (cat == 'all') return true;

    // Direct match
    if (pCat == cat || pCat.contains(cat) || cat.contains(pCat)) {
      return true;
    }

    // Vehicles
    if (cat.contains('vehic')) {
      return pCat.contains('vehic') ||
          pCat.contains('tractor') ||
          pCat.contains('machin') ||
          pSub.contains('tractor') ||
          pSub.contains('truck') ||
          pSub.contains('motor') ||
          pSub.contains('bike') ||
          pSub.contains('haulage') ||
          pName.contains('motor') ||
          pName.contains('truck') ||
          pName.contains('car') ||
          pName.contains('bike') ||
          pName.contains('dzire') ||
          pName.contains('battery') ||
          pName.contains('tipper');
    }

    // Property
    if (cat.contains('prop')) {
      return pCat.contains('prop') ||
          pCat.contains('land') ||
          pCat.contains('real') ||
          pCat.contains('house') ||
          pSub.contains('storage') ||
          pSub.contains('warehouse') ||
          pSub.contains('building') ||
          pName.contains('warehouse') ||
          pName.contains('building') ||
          pName.contains('land') ||
          pName.contains('house') ||
          pName.contains('steel');
    }

    // Phones & Tablets
    if (cat.contains('phone') || cat.contains('tablet')) {
      return pCat.contains('phone') ||
          pCat.contains('tablet') ||
          pCat.contains('mobile') ||
          pSub.contains('phone') ||
          pSub.contains('tablet') ||
          pSub.contains('smartphone') ||
          pName.contains('phone') ||
          pName.contains('tablet') ||
          pName.contains('smartphone') ||
          pName.contains('5g') ||
          pName.contains('ipad');
    }

    // Electronics
    if (cat.contains('elect')) {
      return pCat.contains('elect') ||
          pCat.contains('tech') ||
          pCat.contains('comput') ||
          pCat.contains('gadget') ||
          pSub.contains('elect') ||
          pSub.contains('sensor') ||
          pSub.contains('drone') ||
          pSub.contains('laptop') ||
          pSub.contains('solar') ||
          pName.contains('laptop') ||
          pName.contains('computer') ||
          pName.contains('drone') ||
          pName.contains('battery') ||
          pName.contains('sensor') ||
          pName.contains('solar');
    }

    // Home, Furniture & Appliances
    if (cat.contains('furn') || cat.contains('home') || cat.contains('appliance')) {
      return pCat.contains('furn') ||
          pCat.contains('home') ||
          pCat.contains('appliance') ||
          pSub.contains('furniture') ||
          pSub.contains('mattress') ||
          pSub.contains('shelf') ||
          pName.contains('furniture') ||
          pName.contains('mattress') ||
          pName.contains('shelf') ||
          pName.contains('sofa') ||
          pName.contains('bamboo') ||
          pName.contains('bed');
    }

    // Fruits
    if (cat.contains('fruit')) {
      return pCat.contains('fruit') ||
          pCat.contains('citrus') ||
          pCat.contains('crop') ||
          pCat.contains('agri') ||
          pSub.contains('fruit') ||
          pSub.contains('horticult') ||
          pName.contains('orange') ||
          pName.contains('peach') ||
          pName.contains('apple') ||
          pName.contains('fruit') ||
          pName.contains('crate') ||
          pName.contains('seed') ||
          pName.contains('urea');
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(selectedSidebarIndexProvider);
    final selectedSubcategory = ref.watch(selectedSubcategoryProvider);
    final activeFilter = ref.watch(activeFilterProvider);
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final priceRange = ref.watch(priceRangeFilterProvider);
    final productsAsync = ref.watch(productsProvider);
    final cartItems = ref.watch(cartProvider);
    final cartCount = cartItems.length;

    final safeCategoryIndex = selectedIndex.clamp(0, _approvedCategoryTiles.length - 1);
    final activeTile = _approvedCategoryTiles[safeCategoryIndex];
    final activeCategoryTitle = activeTile.title;

    if (_lastCategory != activeCategoryTitle ||
        _lastSubcategory != selectedSubcategory ||
        _lastFilter != activeFilter ||
        _lastSearch != searchQuery ||
        _lastPriceBucket != priceRange.bucketId) {
      _lastCategory = activeCategoryTitle;
      _lastSubcategory = selectedSubcategory;
      _lastFilter = activeFilter;
      _lastSearch = searchQuery;
      _lastPriceBucket = priceRange.bucketId;
      _visibleCount = 10;
    }

    final catalogSubs = ref.watch(subcategoriesProvider).value ?? const <SubcategoryModel>[];
    final backendCategories = ref.watch(categoriesProvider).value ?? const <CategoryModel>[];
    final derivedSubs = marketplaceSubcategoryTitles(
      catalogSubs: catalogSubs,
      categories: backendCategories,
      selectedCategoryTitle: activeCategoryTitle,
    );

    final Set<String> subcatSet = {'All'};
    for (final defSub in activeTile.defaultSubcategories) {
      subcatSet.add(defSub);
    }
    for (final dSub in derivedSubs) {
      if (dSub != 'Other' && dSub.isNotEmpty) {
        subcatSet.add(dSub);
      }
    }
    final subcategoriesList = subcatSet.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F1),
      body: RefreshIndicator(
        onRefresh: _refreshCategoryPage,
        color: const Color(0xFF176B3A),
        backgroundColor: Colors.white,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            // ── 1. Top Bar Header (Logo, Language Pill, Cart, Bell) ──
            SliverToBoxAdapter(
              child: _buildTopHeader(context, cartCount),
            ),

            // ── 2. Full-Width Search Bar (Comfortable Height, Rounded, Forest-Green Accents, Filter) ──
            SliverToBoxAdapter(
              child: _buildCategorySearchBar(),
            ),

            // ── 3. Category Section Container (Clean White Section with Grid of 6 Tiles) ──
            SliverToBoxAdapter(
              child: _buildCategorySectionContainer(safeCategoryIndex),
            ),

            // ── 3. Subcategories Header & Horizontal Rail ──
            SliverToBoxAdapter(
              child: _buildSubcategoriesRail(
                activeCategoryTitle: activeCategoryTitle,
                subcategories: subcategoriesList,
                selectedSubcategory: selectedSubcategory,
              ),
            ),

            // ── 4. Product Information Bar & Sorting ──
            SliverToBoxAdapter(
              child: productsAsync.maybeWhen(
                data: (allProducts) {
                  var filtered = allProducts.where((p) => _productBelongsToCategory(p, activeCategoryTitle)).toList();
                  if (selectedSubcategory != null && selectedSubcategory.isNotEmpty && selectedSubcategory != 'All') {
                    final target = selectedSubcategory.toLowerCase();
                    filtered = filtered.where((p) {
                      final sub = p.subcategory.toLowerCase();
                      final name = p.name.toLowerCase();
                      final desc = p.description.toLowerCase();
                      return sub.contains(target) || target.contains(sub) ||
                             name.contains(target) || desc.contains(target);
                    }).toList();
                  }
                  if (searchQuery.isNotEmpty) {
                    filtered = filtered.where((p) =>
                      p.name.toLowerCase().contains(searchQuery) ||
                      p.description.toLowerCase().contains(searchQuery) ||
                      p.category.toLowerCase().contains(searchQuery)
                    ).toList();
                  }
                  return _buildProductInfoBar(filtered.length, activeFilter);
                },
                orElse: () => _buildProductInfoBar(0, activeFilter),
              ),
            ),

            // ── 5. Product Listing (Horizontal Cards) ──
            ..._buildProductSlivers(
              context: context,
              productsAsync: productsAsync,
              activeCategoryTitle: activeCategoryTitle,
              selectedSubcategory: selectedSubcategory,
              activeFilter: activeFilter,
              priceRange: priceRange,
              searchQuery: searchQuery,
              visibleCount: _visibleCount,
              isLoadingMore: _isLoadingMore,
              isSwitching: _isSwitching,
              onLoadMore: _loadMore,
              onUpdateTotal: (count) {
                _currentTotal = count;
              },
            ),

            // ── 6. Bottom Navigation Padding ──
            const SliverToBoxAdapter(
              child: SizedBox(height: 100),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 1. TOP HEADER ROW (Logo + Language Pill + Cart + Bell)
  // ═══════════════════════════════════════════════════════════
  Widget _buildTopHeader(BuildContext context, int cartCount) {
    return Container(
      color: const Color(0xFFF1F7F1),
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 8,
        16,
        6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo (Left)
          Image.asset(
            'assets/images/agri_shop_logo_horizontal.png',
            height: 38,
            fit: BoxFit.contain,
          ),
          const Spacer(),

          // Language Selector Pill (🌐 EN v)
          const LanguageToggleButton(),
          const SizedBox(width: 14),

          // Cart Icon with Badge
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CartGatekeeperScreen(),
                ),
              );
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.shopping_cart_outlined,
                  size: 24,
                  color: Color(0xFF176B3A),
                ),
                if (cartCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Color(0xFFDC2626),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$cartCount',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          height: 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),

          // Notification Bell
          GestureDetector(
            onTap: () {
              final l10n = AppLocalizations.of(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n?.noNewNotifications ?? 'No new notifications'),
                  duration: const Duration(seconds: 1),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: const Color(0xFF176B3A),
                  margin: const EdgeInsets.all(20),
                ),
              );
            },
            child: const Icon(
              Icons.notifications_none_rounded,
              size: 25,
              color: Color(0xFF176B3A),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 2. SEARCH BAR (Separate Full-Width Row directly below header)
  // ═══════════════════════════════════════════════════════════
  Widget _buildCategorySearchBar() {
    final priceFilterActive = ref.watch(priceRangeFilterProvider).isActive;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _searchFocusNode.hasFocus
              ? const Color(0xFF176B3A)
              : const Color(0xFFE2EBE3),
          width: _searchFocusNode.hasFocus ? 1.5 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: _searchFocusNode.hasFocus
                ? const Color(0xFF176B3A).withValues(alpha: 0.10)
                : Colors.black.withValues(alpha: 0.035),
            blurRadius: _searchFocusNode.hasFocus ? 8 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(width: 14),
          const Icon(
            Icons.search_rounded,
            size: 22,
            color: Color(0xFF176B3A),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                final selectedIndex = ref.read(selectedSidebarIndexProvider);
                final safeIndex = selectedIndex.clamp(0, _approvedCategoryTiles.length - 1);
                final currentCat = _approvedCategoryTiles[safeIndex].title;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SearchScreen(
                      initialQuery: _searchController.text,
                      initialCategory: currentCat,
                    ),
                  ),
                );
              },
              child: AbsorbPointer(
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  cursorColor: const Color(0xFF176B3A),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111827),
                  ),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)?.searchProductsCategoriesHint ??
                        'Search products, brands or categories...',
                    hintStyle: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF9CA3AF),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
          ),
          if (_searchController.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                ref.read(searchQueryProvider.notifier).set('');
                setState(() {});
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: Color(0xFF9CA3AF),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 7),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  HapticFeedback.lightImpact();
                  MarketplacePriceFilterChip.openSheet(context);
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: priceFilterActive
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFF1F7F1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: priceFilterActive
                          ? const Color(0xFF176B3A)
                          : const Color(0xFFE2EBE3),
                      width: 1,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.tune_rounded,
                      size: 19,
                      color: Color(0xFF176B3A),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 2. CATEGORY SECTION CONTAINER (White Box with 6 Tiles)
  // ═══════════════════════════════════════════════════════════
  Widget _buildCategorySectionContainer(int selectedIndex) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2EBE3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title Row
          Row(
            children: [
              Container(
                width: 3.5,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFF176B3A),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                AppLocalizations.of(context)?.categories ?? 'Categories',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF111827),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  ref.read(selectedSidebarIndexProvider.notifier).set(0);
                  ref.read(selectedSubcategoryProvider.notifier).set(null);
                  _triggerCategorySwitch();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)?.seeAll ?? 'See All',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF176B3A),
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: Color(0xFF176B3A),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 4-column Responsive Category Grid matching approved design
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 600 ? 6 : 4;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _approvedCategoryTiles.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.88,
                ),
                itemBuilder: (context, index) {
                  final item = _approvedCategoryTiles[index];
                  final isSelected = index == selectedIndex;
                  return _buildCategoryTile(item, index, isSelected);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(_ApprovedCategoryTile item, int index, bool isSelected) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        ref.read(selectedSidebarIndexProvider.notifier).set(index);
        ref.read(selectedSubcategoryProvider.notifier).set(null);
        _triggerCategorySwitch();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF9FDF9) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFE2EBE3),
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF176B3A).withValues(alpha: 0.12),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.015),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(isSelected ? 10.5 : 11),
          child: Column(
            children: [
              // Category Image (Top Area)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 5, 4, 3),
                  child: Center(
                    child: Image.asset(
                      item.asset,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.category_outlined,
                        size: 26,
                        color: Color(0xFF176B3A),
                      ),
                    ),
                  ),
                ),
              ),

              // Category Label (Solid Forest Green Banner if selected; Clean text if unselected)
              if (isSelected)
                Container(
                  width: double.infinity,
                  height: 22,
                  color: const Color(0xFF176B3A),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    context.trCategory(item.title),
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  height: 24,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                  child: Text(
                    context.trCategory(item.title),
                    style: GoogleFonts.plusJakartaSans(
                      color: const Color(0xFF202B25),
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      height: 1.15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 3. SUBCATEGORIES RAIL (Header + Horizontally Scrollable Chips)
  // ═══════════════════════════════════════════════════════════
  Widget _buildSubcategoriesRail({
    required String activeCategoryTitle,
    required List<String> subcategories,
    required String? selectedSubcategory,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Subcategories Section Header
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
          child: Row(
            children: [
              Container(
                width: 3.5,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFF176B3A),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                context.trCategory(activeCategoryTitle),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF111827),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  ref.read(selectedSubcategoryProvider.notifier).set(null);
                  _triggerCategorySwitch();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppLocalizations.of(context)?.seeAll ?? 'See All',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF176B3A),
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: Color(0xFF176B3A),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Horizontally Scrollable Category Filter Chips
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: subcategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final chipTitle = subcategories[index];
              final isAll = chipTitle == 'All';
              final isSelected = isAll
                  ? (selectedSubcategory == null || selectedSubcategory == 'All' || selectedSubcategory.isEmpty)
                  : (selectedSubcategory?.toLowerCase() == chipTitle.toLowerCase());

              return GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref.read(selectedSubcategoryProvider.notifier).set(isAll ? null : chipTitle);
                  _triggerCategorySwitch();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF176B3A) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFE2EBE3),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isSelected ? 0.08 : 0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Text(
                    isAll
                        ? (AppLocalizations.of(context)?.all ?? 'All')
                        : context.trCategory(chipTitle),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF202B25),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 4. PRODUCT INFORMATION BAR & SORTING
  // ═══════════════════════════════════════════════════════════
  Widget _buildProductInfoBar(int totalCount, String activeFilter) {
    final l10n = AppLocalizations.of(context);
    final localizedFilter = context.trCategory(activeFilter);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFE2EBE3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Available Products Count
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.inventory_2_outlined,
                  size: 15,
                  color: Color(0xFF176B3A),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n?.nProductsAvailable(totalCount) ?? '$totalCount Products Available',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF202B25),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Clean Sorting Control PopupMenuButton
          PopupMenuButton<String>(
            initialValue: activeFilter,
            onSelected: (val) {
              HapticFeedback.selectionClick();
              ref.read(activeFilterProvider.notifier).set(val);
              _triggerCategorySwitch();
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F7F1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFE2EBE3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n?.sortPrefix(localizedFilter) ?? 'Sort: $localizedFilter',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF176B3A),
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.swap_vert_rounded,
                    size: 15,
                    color: Color(0xFF176B3A),
                  ),
                ],
              ),
            ),
            itemBuilder: (context) => [
              for (final opt in marketplaceProductSortOptions)
                PopupMenuItem(
                  value: opt,
                  child: Row(
                    children: [
                      if (activeFilter == opt)
                        const Icon(Icons.check_rounded, size: 16, color: Color(0xFF176B3A))
                      else
                        const SizedBox(width: 16),
                      const SizedBox(width: 6),
                      Text(
                        context.trCategory(opt),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: activeFilter == opt ? FontWeight.w800 : FontWeight.w600,
                          color: activeFilter == opt ? const Color(0xFF176B3A) : const Color(0xFF202B25),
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

  // ═══════════════════════════════════════════════════════════
  // 5. PRODUCT LISTING SLIVERS (Horizontal Product Cards)
  // ═══════════════════════════════════════════════════════════
  List<Widget> _buildProductSlivers({
    required BuildContext context,
    required AsyncValue<List<Product>> productsAsync,
    required String activeCategoryTitle,
    required String? selectedSubcategory,
    required String activeFilter,
    required ProductPriceRangeSelection priceRange,
    required String searchQuery,
    required int visibleCount,
    required bool isLoadingMore,
    required bool isSwitching,
    required VoidCallback onLoadMore,
    required ValueChanged<int>? onUpdateTotal,
  }) {
    if (isSwitching) {
      return buildCategorySkeletonSlivers(context, ViewType.rectangle, count: 4);
    }

    return productsAsync.when(
      loading: () => buildCategorySkeletonSlivers(context, ViewType.rectangle, count: 4),
      error: (e, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                '${AppLocalizations.of(context)?.errorLoadingProducts ?? 'Error loading products'}: $e',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
      data: (allProducts) {
        // 1. Filter by category
        var products = allProducts.where((p) => _productBelongsToCategory(p, activeCategoryTitle)).toList();

        // 2. Filter by subcategory
        if (selectedSubcategory != null && selectedSubcategory.isNotEmpty && selectedSubcategory != 'All') {
          final target = selectedSubcategory.toLowerCase();
          products = products.where((p) {
            final sub = p.subcategory.toLowerCase();
            final name = p.name.toLowerCase();
            final desc = p.description.toLowerCase();
            return sub.contains(target) || target.contains(sub) ||
                   name.contains(target) || desc.contains(target);
          }).toList();
        }

        // 3. Filter by search query
        if (searchQuery.isNotEmpty) {
          products = products.where((p) =>
            p.name.toLowerCase().contains(searchQuery) ||
            p.description.toLowerCase().contains(searchQuery) ||
            p.category.toLowerCase().contains(searchQuery)
          ).toList();
        }

        // 4. Price range filter
        if (priceRange.isActive) {
          products = filterProductsByMarketplacePrice(products, priceRange);
        }

        // 5. Sorting
        products = applyProductListFilter(products, activeFilter);

        WidgetsBinding.instance.addPostFrameCallback((_) {
          onUpdateTotal?.call(products.length);
        });

        final visibleProducts = products.take(visibleCount).toList();

        // Empty state
        if (products.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE2EBE3)),
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          size: 34,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        searchQuery.isNotEmpty
                            ? (AppLocalizations.of(context)?.noProductsMatchSearch ??
                                'No products match your search')
                            : (AppLocalizations.of(context)?.noProductsFoundInCategory(
                                    context.trCategory(activeCategoryTitle)) ??
                                'No products found in $activeCategoryTitle'),
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF202B25),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppLocalizations.of(context)?.tryAnotherSubcategoryOrFilter ??
                            'Try choosing another subcategory or filter.',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          color: const Color(0xFF6B7280),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          ref.read(selectedSubcategoryProvider.notifier).set(null);
                          ref.read(searchQueryProvider.notifier).set('');
                          _searchController.clear();
                          _triggerCategorySwitch();
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: const Color(0xFF176B3A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          AppLocalizations.of(context)?.resetFilters ?? 'Reset Filters',
                          style: GoogleFonts.plusJakartaSans(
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
          ];
        }

        final List<Widget> slivers = [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CategoryProductCard(product: visibleProducts[i]),
                ),
                childCount: visibleProducts.length,
              ),
            ),
          ),
        ];

        // Progressive loading indicator
        if (visibleCount < products.length) {
          if (isLoadingMore) {
            slivers.addAll(buildCategorySkeletonSlivers(context, ViewType.rectangle, count: 2));
          } else {
            slivers.add(
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  child: Center(
                    child: InkWell(
                      onTap: onLoadMore,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE2EBE3)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF176B3A),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)?.showingOfScrollMore(
                                    visibleProducts.length,
                                    products.length,
                                  ) ??
                                  'Showing ${visibleProducts.length} of ${products.length} • Scroll for more',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF176B3A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        }

        return slivers;
      },
    );
  }
}
