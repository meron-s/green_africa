import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/pages/category_page.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/category_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/chat_gatekeeper_screen.dart';
import 'package:ecommerce_app_1/features/profile/presentation/screens/auth_gatekeeper_screen.dart';
import 'package:ecommerce_app_1/features/saved/presentation/screens/saved_screen.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/data/models/promotion_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/bottom_nav_visibility_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/price_range_filter_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_category_tile.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/core/utils/product_list_filters.dart';
import 'package:ecommerce_app_1/core/widgets/home_discover_toolbar.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_subcategory_rail.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_top_bar.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/core/widgets/sliding_marketplace_bottom_nav.dart';
import '../widgets/harvest_picks_drawer.dart';
import '../widgets/product_card.dart';
import '../widgets/product_skeleton.dart';
import '../widgets/ads_sliding_banner.dart';
import '../widgets/ads_popup_widget.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage>
    with TickerProviderStateMixin {
  final PageController _bannerController = PageController();
  final ScrollController _homeScrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  int _currentPage = 0;
  late Timer _timer;
  bool _showBackToTop = false;
  late AnimationController _shimmerController;

  int _homeVisibleCount = 10;
  bool _homeIsLoadingMore = false;
  bool _isHomeRefreshing = false;
  String? _lastHomeCategory;
  String? _lastHomeSearch;
  String? _lastHomePriceBucket;

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
    _homeScrollController.addListener(_onHomeScroll);
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(categoriesProvider);
      ref.read(categoriesProvider.future);
    });
  }

  void _onHomeScroll() {
    if (!_homeScrollController.hasClients) return;

    if (_homeScrollController.offset > 200 && !_showBackToTop) {
      setState(() => _showBackToTop = true);
    } else if (_homeScrollController.offset <= 200 && _showBackToTop) {
      setState(() => _showBackToTop = false);
    }

    reportScrollPositionForBottomNav(ref, _homeScrollController.position);

    final maxScroll = _homeScrollController.position.maxScrollExtent;
    final currentScroll = _homeScrollController.position.pixels;
    if (maxScroll - currentScroll <= 280 && !_homeIsLoadingMore) {
      _loadMoreHomeProducts();
    }
  }

  Future<void> _loadMoreHomeProducts() async {
    if (_homeIsLoadingMore) return;
    final total = ref.read(filteredProductsProvider).length;
    if (_homeVisibleCount >= total) return;
    setState(() => _homeIsLoadingMore = true);
    await Future.delayed(const Duration(milliseconds: 260));
    if (mounted) {
      setState(() {
        _homeVisibleCount += 10;
        _homeIsLoadingMore = false;
      });
    }
  }

  void _startBannerTimer() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_bannerController.hasClients) {
        _currentPage = (_currentPage + 1) % 3;
        _bannerController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 900),
          curve: Curves.fastOutSlowIn,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _bannerController.dispose();
    _homeScrollController.dispose();
    _searchController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(bottomNavIndexProvider);
    final bottomNavVisible = ref.watch(bottomNavVisibleProvider);

    ref.listen<int>(bottomNavIndexProvider, (previous, next) {
      if (previous != next) {
        ref.read(bottomNavVisibleProvider.notifier).resetTracking();
      }
    });

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.marketplaceCanvas,
      drawer: const HarvestPicksDrawer(),
      appBar: null,
      body: MarketplaceScrollBottomNavListener(
        child: Stack(
          children: [
            _buildBodyContent(selectedIndex),
            if (selectedIndex == 2) ...[
              if (_showBackToTop) _buildScrollToTopButton(bottomNavVisible),
              _buildPopupAds(),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SlidingMarketplaceBottomNav(
        currentIndex: selectedIndex,
        onTap: (index) => ref.read(bottomNavIndexProvider.notifier).set(index),
      ),
    );
  }

  Widget _buildBodyContent(int index) {
    switch (index) {
      case 0:
        return const SavedScreen();
      case 1:
        return const CategoryPage();
      case 2:
        return _buildHomeContent();
      case 3:
        return const ChatGatekeeperScreen();
      case 4:
        return const AuthGatekeeperScreen();
      default:
        return _buildHomeContent();
    }
  }

  Widget _buildScrollToTopButton(bool bottomNavVisible) {
    final navHeight = SlidingMarketplaceBottomNav.totalHeight(context);
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOutCubic,
      bottom: bottomNavVisible ? navHeight + 16 : 24,
      left: 20,
      child: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 300),
        tween: Tween(begin: 0, end: 1),
        builder: (context, value, child) => Transform.scale(
          scale: value,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () => _homeScrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 800),
                curve: Curves.fastOutSlowIn,
              ),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_upward_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _refreshHome() async {
    setState(() {
      _isHomeRefreshing = true;
      _homeVisibleCount = 10;
    });
    try {
      ref.invalidate(categoriesProvider);
      await Future.wait([
        ref.read(productsProvider.notifier).refresh(),
        ref.read(promotionsProvider.notifier).refresh(),
        ref.read(categoriesProvider.future),
      ]);
    } finally {
      if (mounted) {
        setState(() => _isHomeRefreshing = false);
      }
    }
  }

  Widget _buildHomeContent() {
    final productsAsync = ref.watch(productsProvider);
    final promotionsAsync = ref.watch(promotionsProvider);
    final filteredProducts = ref.watch(filteredProductsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final search = ref.watch(searchQueryProvider);
    final priceBucketId = ref.watch(
      priceRangeFilterProvider.select((s) => s.bucketId),
    );
    if (_lastHomeCategory != selectedCategory ||
        _lastHomeSearch != search ||
        _lastHomePriceBucket != priceBucketId) {
      _lastHomeCategory = selectedCategory;
      _lastHomeSearch = search;
      _lastHomePriceBucket = priceBucketId;
      _homeVisibleCount = 10;
    }

    List<Widget> buildProductsBody() {
      final isInitialProductsLoad =
          productsAsync.isLoading && !productsAsync.hasValue;

      if (isInitialProductsLoad || _isHomeRefreshing) {
        return [
          const SliverToBoxAdapter(
            child: HomeProductsFeedSkeleton(count: 6),
          ),
        ];
      }

      return productsAsync.when(
        loading: () => [
          const SliverToBoxAdapter(
            child: HomeProductsFeedSkeleton(count: 6),
          ),
        ],
        skipLoadingOnReload: true,
        error: (e, st) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
                child: Column(
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                    const SizedBox(height: 12),
                    Text(
                      'Error Loading Products',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () =>
                          ref.read(productsProvider.notifier).refresh(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Retry',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        data: (products) {
          if (products.isEmpty) {
            return [
              SliverToBoxAdapter(child: _buildEmptyProducts()),
            ];
          }
          return [
            const SliverToBoxAdapter(child: SizedBox(height: 4)),
            SliverToBoxAdapter(child: _buildHomeAdsSlider()),
            SliverToBoxAdapter(
              child: promotionsAsync.when(
                data: (promos) => promos.isNotEmpty
                    ? _buildPromoBanner(promos)
                    : const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 16)),
            SliverToBoxAdapter(
              child: _buildSectionHeader(
                selectedCategory != 'All' && selectedCategory.isNotEmpty
                    ? '${AppLocalizations.of(context)?.freshHarvest ?? 'Fresh Produce'} • ${context.trCategory(selectedCategory)}'
                    : (AppLocalizations.of(context)?.freshHarvest ??
                          'Fresh Produce'),
              ),
            ),
            if (filteredProducts.isEmpty)
              SliverToBoxAdapter(child: _buildNoResultsMessage())
            else
              SliverToBoxAdapter(
                child: _buildVerticalProductFeed(
                  filteredProducts,
                  priceBucketId: priceBucketId,
                ),
              ),
          ];
        },
      );
    }

    final productSlivers = buildProductsBody();

    return RefreshIndicator(
      onRefresh: _refreshHome,
      color: AppColors.primaryGreen,
      backgroundColor: Colors.white,
      displacement: 48,
      edgeOffset: 8,
      child: CustomScrollView(
        controller: _homeScrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          const SliverToBoxAdapter(child: MarketplaceTopBar()),
          const SliverToBoxAdapter(child: HomeDiscoverHeadline()),
          SliverPersistentHeader(
            pinned: true,
            delegate: HomeStickySearchFilterDelegate(
              extent: HomeStickySearchFilterBar.preferredHeight,
            ),
          ),
          SliverToBoxAdapter(child: _buildHomeCategoriesSection()),
          ...productSlivers,
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }

  Widget _buildNoResultsMessage() {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            l10n?.noProductsMatchSearch ?? 'No products found',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n?.tryAnotherCategory ??
                'Try adjusting your search or category filters',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              color: Colors.grey.shade400,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              ref.read(searchQueryProvider.notifier).set('');
              ref.read(selectedCategoryProvider.notifier).set('All');
              ref.read(selectedSubcategoryProvider.notifier).set(null);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              l10n?.clearFilters ?? 'Clear Filters',
              style: GoogleFonts.plusJakartaSans(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner(List<Promotion> promos) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      height: 90,
      child: PageView.builder(
        itemCount: promos.length,
        itemBuilder: (context, i) {
          final promo = promos[i];
          return Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryGreenDark, AppColors.primaryGreen],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        promo.displayDiscount,
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        'Use code: ${promo.code}',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'CLAIM',
                    style: GoogleFonts.plusJakartaSans(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyProducts() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.eco_outlined, size: 80, color: AppColors.emerald200),
          const SizedBox(height: 16),
          Text(
            l10n.noProductsYet,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.noProductsDesc,
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              color: Colors.grey.shade400,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => ref.read(productsProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded, color: Colors.white),
            label: Text(
              l10n.retry,
              style: const TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    final name = category.toLowerCase();
    if (name.contains('vehicle') || name.contains('car') || name.contains('auto')) {
      return Icons.directions_car_rounded;
    }
    if (name.contains('property') || name.contains('house') || name.contains('real estate')) {
      return Icons.home_work_rounded;
    }
    if (name.contains('phone') || name.contains('tablet') || name.contains('mobile')) {
      return Icons.phone_android_rounded;
    }
    if (name.contains('electronic') || name.contains('laptop') || name.contains('computer')) {
      return Icons.laptop_mac_rounded;
    }
    if (name.contains('furniture') || name.contains('appliance') || name.contains('home')) {
      return Icons.chair_rounded;
    }
    if (name.contains('fruit')) {
      return Icons.apple_rounded;
    }
    if (name.contains('fertilizer') ||
        name.contains('soil') ||
        name.contains('compost') ||
        name.contains('bio-fertilizer')) {
      return Icons.spa_outlined;
    }
    if (name.contains('defense') ||
        name.contains('protect') ||
        name.contains('chemical') ||
        name.contains('pesticide')) {
      return Icons.shield_outlined;
    }
    if (name.contains('seed') ||
        name.contains('seedling') ||
        name.contains('planting') ||
        name.contains('material')) {
      return Icons.grass_rounded;
    }
    if (name.contains('irrigation') ||
        name.contains('water') ||
        name.contains('solar') ||
        name.contains('pump')) {
      return Icons.water_drop_outlined;
    }
    if (name.contains('livestock') ||
        name.contains('animal') ||
        name.contains('veterinary') ||
        name.contains('nutrition') ||
        name.contains('feed') ||
        name.contains('aquaculture')) {
      return Icons.pets_outlined;
    }
    if (name.contains('tractor') ||
        name.contains('machinery') ||
        name.contains('heavy machine') ||
        name.contains('implement')) {
      return Icons.agriculture_rounded;
    }
    if (name.contains('post-harvest') ||
        name.contains('processing') ||
        name.contains('storage')) {
      return Icons.inventory_2_outlined;
    }
    if (name.contains('infrastructure') ||
        name.contains('greenhouse') ||
        name.contains('fencing') ||
        name.contains('protected')) {
      return Icons.fence_outlined;
    }
    if (name.contains('spare') ||
        name.contains('part') ||
        name.contains('wear') ||
        name.contains('maintenance')) {
      return Icons.settings_suggest_outlined;
    }
    if (name.contains('tool') || name.contains('hardware')) {
      return Icons.build_outlined;
    }
    if (name.contains('veg') || name.contains('crop')) {
      return Icons.eco_outlined;
    }
    if (name.contains('fruit')) {
      return Icons.apple_rounded;
    }
    if (name.contains('grain') ||
        name.contains('teff') ||
        name.contains('wheat') ||
        name.contains('cereal')) {
      return Icons.grain_rounded;
    }
    if (name.contains('dairy') || name.contains('milk')) {
      return Icons.local_drink_outlined;
    }
    if (name.contains('coffee') || name.contains('spice')) {
      return Icons.coffee_rounded;
    }
    if (name.contains('honey')) {
      return Icons.hive_outlined;
    }
    if (name.contains('all')) {
      return Icons.apps_rounded;
    }
    return Icons.category_outlined;
  }

  List<_HomeCategoryItem> _homeCategoryItemsFromApi(List<CategoryModel> cats) {
    final l10n = AppLocalizations.of(context);
    final items = <_HomeCategoryItem>[
      _HomeCategoryItem(
        rawTitle: 'All',
        displayTitle: l10n?.all ?? 'All',
        icon: Icons.apps_rounded,
        isAll: true,
      ),
    ];

    final seen = <String>{};
    for (final cat in cats) {
      final title = cat.title.trim();
      if (title.isEmpty) continue;
      final key = title.toLowerCase();
      if (!seen.add(key)) continue;
      items.add(
        _HomeCategoryItem(
          rawTitle: title,
          displayTitle: context.trCategory(title),
          icon: _getCategoryIcon(title),
          image: cat.image,
          isAll: false,
        ),
      );
    }
    return items;
  }

  Widget _buildHomeCategoriesSection() {
    final l10n = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final selectedSubcategory = ref.watch(selectedSubcategoryProvider);

    final showSubcategories =
        selectedCategory != 'All' && selectedCategory.isNotEmpty;
    final catalogCategories =
        categoriesAsync.value ?? const <CategoryModel>[];
    final catalogSubs =
        ref.watch(subcategoriesProvider).value ?? const <SubcategoryModel>[];
    final subcategories = showSubcategories
        ? deriveSubcategoriesForCategory(
            categoryTitle: selectedCategory,
            categories: catalogCategories,
            catalogSubs: catalogSubs,
          )
        : const <String>[];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.marketplaceCanvas,
        border: Border(
          top: BorderSide(color: AppColors.borderSoft, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n?.categories ?? 'Categories',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 12),
          categoriesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ),
            error: (_, __) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Could not load categories',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(categoriesProvider),
                  child: Text(
                    'Retry',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
              ],
            ),
            data: (cats) {
              final items = _homeCategoryItemsFromApi(cats);
              if (items.length <= 1) {
                return Text(
                  'No categories yet',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                );
              }
              return Column(
                children: _buildCategoryRows(items, selectedCategory),
              );
            },
          ),
          if (showSubcategories && subcategories.isNotEmpty)
            MarketplaceSubcategorySection(
              subcategories: subcategories,
              selectedSubcategory: selectedSubcategory,
              onSelect: (value) {
                ref
                    .read(selectedSubcategoryProvider.notifier)
                    .set(value.isEmpty ? null : value);
                setState(() => _homeVisibleCount = 10);
              },
            ),
        ],
      ),
    );
  }

  List<Widget> _buildCategoryRows(
    List<_HomeCategoryItem> items,
    String selectedCategory,
  ) {
    final List<Widget> rows = [];
    for (int i = 0; i < items.length; i += 4) {
      final end = (i + 4 < items.length) ? i + 4 : items.length;
      final chunk = items.sublist(i, end);
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int j = 0; j < 4; j++)
              Expanded(
                child: j < chunk.length
                    ? _buildCategoryGridItem(chunk[j], selectedCategory)
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      );
      if (end < items.length) {
        rows.add(const SizedBox(height: 10));
      }
    }
    return rows;
  }

  Widget _buildCategoryGridItem(
    _HomeCategoryItem item,
    String selectedCategory,
  ) {
    final bool isSelected;
    if (item.isAll) {
      isSelected = selectedCategory == 'All' || selectedCategory.isEmpty;
    } else {
      isSelected =
          selectedCategory.trim().toLowerCase() ==
          item.rawTitle.trim().toLowerCase();
    }

    return MarketplaceCategoryTile(
      title: item.isAll
          ? item.displayTitle
          : context.trCategory(item.displayTitle),
      isSelected: isSelected,
      imageUrl: item.image,
      icon: item.icon,
      showIconWhenNoImage: item.isAll,
      onTap: () {
        ref.read(selectedSubcategoryProvider.notifier).set(null);
        if (item.isAll) {
          ref.read(selectedCategoryProvider.notifier).set('All');
        } else if (isSelected) {
          ref.read(selectedCategoryProvider.notifier).set('All');
        } else {
          ref.read(selectedCategoryProvider.notifier).set(item.rawTitle);
        }
        setState(() => _homeVisibleCount = 10);
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    final l10n = AppLocalizations.of(context);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final isFiltered = selectedCategory != 'All' && selectedCategory.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111827),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isFiltered) ...[
            const SizedBox(width: 8),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  ref.read(selectedCategoryProvider.notifier).set('All');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.emerald50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryGreen.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        size: 14,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n?.clearFilters ?? 'All',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVerticalProductFeed(
    List<Product> products, {
    String? priceBucketId,
  }) {
    final visibleProducts = products.take(_homeVisibleCount).toList();
    final hasMore = _homeVisibleCount < products.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ProductGridMetrics.horizontalPadding,
          ),
          child: GridView.builder(
            key: ValueKey(
              'home_grid_${priceBucketId ?? 'all'}_${products.length}',
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleProducts.length,
            gridDelegate: ProductGridMetrics.delegate(
              context,
              reservedTop: 470,
              reservedBottom: 100,
            ),
            itemBuilder: (context, index) => ProductCard(
              product: visibleProducts[index],
              heroTag: 'grid_${visibleProducts[index].id}',
            ),
          ),
        ),
        if (hasMore) ...[
          if (_homeIsLoadingMore)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: HomeProductsFeedSkeleton(count: 2),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: InkWell(
                  onTap: _loadMoreHomeProducts,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.emerald50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.emerald200.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Showing ${visibleProducts.length} of ${products.length} • Scroll for more',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreenDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildHomeAdsSlider() {
    final homeAds = ref.watch(homeAdsProvider);
    if (homeAds.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: AdsSlidingBanner(ads: homeAds, height: 120),
    );
  }

  Widget _buildPopupAds() {
    final popupAds = ref.watch(popupAdsProvider);
    if (popupAds.isEmpty) return const SizedBox.shrink();

    return AdsPopupWidget(
      ads: popupAds,
      showDelay: const Duration(seconds: 8),
      displayDuration: const Duration(seconds: 40),
    );
  }
}

class _HomeCategoryItem {
  final String rawTitle;
  final String displayTitle;
  final IconData icon;
  final String? image;
  final bool isAll;

  const _HomeCategoryItem({
    required this.rawTitle,
    required this.displayTitle,
    required this.icon,
    this.image,
    this.isAll = false,
  });
}
