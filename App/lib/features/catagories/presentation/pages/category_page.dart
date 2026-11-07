import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_category_grid.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_category_tile.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_header_search.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_subcategory_rail.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_top_bar.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/category_provider.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/filter_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_price_filter.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/price_range_filter_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/ads_sliding_banner.dart';
import 'package:ecommerce_app_1/core/utils/catalog_subcategory_filter.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/core/utils/product_list_filters.dart';
import 'package:ecommerce_app_1/core/widgets/sliding_marketplace_bottom_nav.dart';

import '../widgets/category_product_card.dart';
import '../widgets/category_product_skeleton.dart';
import '../widgets/compact_product_card.dart';
import 'package:ecommerce_app_1/core/widgets/shimmer_loading.dart';

class CategoryPage extends ConsumerStatefulWidget {
  const CategoryPage({super.key});

  @override
  ConsumerState<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends ConsumerState<CategoryPage> {
  late final ScrollController _scrollController;
  int _visibleCount = 10;
  bool _isLoadingMore = false;
  bool _isSwitching = false;
  bool _isPullRefreshing = false;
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
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    reportScrollPositionForBottomNav(ref, _scrollController.position);

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;

    // Instagram-style progressive batching: seamless load when 260px from bottom
    if (maxScroll - currentScroll <= 260 &&
        !_isLoadingMore &&
        _visibleCount < _currentTotal) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _visibleCount >= _currentTotal) return;
    setState(() {
      _isLoadingMore = true;
    });
    // Fast 260ms micro-delay so shimmer appears smoothly and gives instant progressive feedback
    await Future.delayed(const Duration(milliseconds: 260));
    if (mounted) {
      setState(() {
        _visibleCount += 10;
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _refreshCategoryPage() async {
    setState(() {
      _isPullRefreshing = true;
      _visibleCount = 10;
    });
    try {
      ref.invalidate(categoriesProvider);
      ref.invalidate(subcategoriesProvider);
      await Future.wait([
        ref.read(productsProvider.notifier).refresh(),
        ref.read(categoriesProvider.future),
        ref.read(subcategoriesProvider.future),
      ]);
    } finally {
      if (mounted) {
        setState(() => _isPullRefreshing = false);
      }
    }
  }

  void _triggerCategorySwitch() {
    if (_isSwitching) return;
    setState(() {
      _isSwitching = true;
      _visibleCount = 10;
    });
    Future.delayed(const Duration(milliseconds: 220), () {
      if (mounted) {
        setState(() {
          _isSwitching = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedIndex = ref.watch(selectedSidebarIndexProvider);
    final viewType = ref.watch(viewTypeProvider);
    final isFilterVisible = ref.watch(filterVisibilityProvider);
    final activeFilter = ref.watch(activeFilterProvider);
    final selectedSubcategory = ref.watch(selectedSubcategoryProvider);

    final productsAsync = ref.watch(productsProvider);
    final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
    final priceRange = ref.watch(priceRangeFilterProvider);

    final filters = marketplaceProductSortOptions;

    final categories = categoriesAsync.maybeWhen(
      data: (v) => v,
      orElse: () => const <CategoryModel>[],
    );
    final selectedIndexSafe = categories.isNotEmpty
        ? selectedIndex.clamp(0, categories.length - 1)
        : 0;
    final selectedCategory = categories.isNotEmpty
        ? categories[selectedIndexSafe]
        : null;

    final currentCatTitle = selectedCategory?.title;
    if (_lastCategory != currentCatTitle ||
        _lastSubcategory != selectedSubcategory ||
        _lastFilter != activeFilter ||
        _lastSearch != searchQuery ||
        _lastPriceBucket != priceRange.bucketId) {
      _lastCategory = currentCatTitle;
      _lastSubcategory = selectedSubcategory;
      _lastFilter = activeFilter;
      _lastSearch = searchQuery;
      _lastPriceBucket = priceRange.bucketId;
      _visibleCount = 10;
    }

    final catalogSubs =
        ref.watch(subcategoriesProvider).value ?? const <SubcategoryModel>[];

    final derivedSubcategories = marketplaceSubcategoryTitles(
      catalogSubs: catalogSubs,
      categories: categories,
      selectedCategory: selectedCategory,
    );

    final productSlivers = _buildProductSlivers(
      context: context,
      productsAsync: productsAsync,
      viewType: viewType,
      categories: categories,
      categoryFilter: selectedCategory?.title,
      selectedSubcategory: selectedSubcategory,
      activeFilter: activeFilter,
      priceRange: priceRange,
      searchQuery: searchQuery,
      visibleCount: _visibleCount,
      isLoadingMore: _isLoadingMore,
      isSwitching: _isSwitching || _isPullRefreshing,
      onLoadMore: _loadMore,
      onUpdateTotal: (count) {
        _currentTotal = count;
      },
    );

    return Scaffold(
      backgroundColor: AppColors.marketplaceCanvas,
      body: RefreshIndicator(
        onRefresh: _refreshCategoryPage,
        color: AppColors.primaryGreen,
        backgroundColor: Colors.white,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: MarketplaceHeaderDelegate(
                MarketplaceTopBar.totalHeight(context),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.logoHeaderBackground,
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.logoHeaderBorder,
                      width: 1,
                    ),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Row(
                  children: [
                    const MarketplacePriceFilterChip(),
                    const SizedBox(width: 10),
                    const Expanded(child: MarketplaceSearchField()),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildCategoryAdsSlider(ref)),
            SliverToBoxAdapter(
              child: Container(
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
                      AppLocalizations.of(context)?.categories ?? 'Categories',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildCategoryCarouselGrid(
                      context: context,
                      categoriesAsync: categoriesAsync,
                      selectedIndex: selectedIndexSafe,
                      onSelect: (index) {
                        HapticFeedback.selectionClick();
                        ref
                            .read(selectedSidebarIndexProvider.notifier)
                            .set(index);
                        ref.read(selectedSubcategoryProvider.notifier).set(null);
                        _triggerCategorySwitch();
                        if (_scrollController.hasClients) {
                          _scrollController.jumpTo(0);
                        }
                      },
                    ),
                    if (derivedSubcategories.isNotEmpty)
                      MarketplaceSubcategorySection(
                        subcategories: derivedSubcategories,
                        selectedSubcategory: selectedSubcategory,
                        onSelect: (value) {
                          HapticFeedback.selectionClick();
                          ref
                              .read(selectedSubcategoryProvider.notifier)
                              .set(value.isEmpty ? null : value);
                          _triggerCategorySwitch();
                        },
                      ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeInOut,
                alignment: Alignment.topCenter,
                child: isFilterVisible
                    ? SizedBox(
                        height: 58,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          physics: const BouncingScrollPhysics(),
                          children: filters
                              .map(
                                (f) => _buildFilterChip(
                                  context,
                                  ref,
                                  f,
                                  activeFilter,
                                  onFilterTap: () {
                                    _triggerCategorySwitch();
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      )
                    : const SizedBox(width: double.infinity, height: 0),
              ),
            ),
            ...productSlivers,
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  static Widget _buildCategoryCarouselGrid({
    required BuildContext context,
    required AsyncValue<List<CategoryModel>> categoriesAsync,
    required int selectedIndex,
    required void Function(int index) onSelect,
  }) {
    Widget skeletonTile() => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SkeletonBox(
              width: 48,
              height: 48,
              borderRadius: BorderRadius.circular(14),
            ),
            const SizedBox(height: 3),
            SkeletonBox(
              width: 46,
              height: 10,
              borderRadius: BorderRadius.circular(3),
            ),
          ],
        );

    return categoriesAsync.when(
      loading: () => ShimmerLoading(
        child: MarketplaceCategoryGrid(
          children: List.generate(4, (_) => skeletonTile()),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();
        return MarketplaceCategoryGrid(
          children: [
            for (var index = 0; index < categories.length; index++)
              MarketplaceCategoryTile(
                title: context.trCategory(categories[index].title),
                icon: _getCategoryIcon(categories[index].title),
                imageUrl: categories[index].image,
                isSelected: index == selectedIndex,
                onTap: () => onSelect(index),
              ),
          ],
        );
      },
    );
  }

  static List<Widget> _buildProductSlivers({
    required BuildContext context,
    required AsyncValue<List<Product>> productsAsync,
    required ViewType viewType,
    required List<CategoryModel> categories,
    required String? categoryFilter,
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
      return buildCategorySkeletonSlivers(context, viewType, count: 6);
    }

    return productsAsync.when(
      loading: () => buildCategorySkeletonSlivers(context, viewType, count: 6),
      error: (e, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Error loading products:\n$e',
                style: const TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
      data: (allProducts) {
        final matchedCategory = categoryFilter != null
            ? categoryByTitleOrId(
                categoryFilter,
                categories,
              )
            : null;

        var products = matchedCategory != null
            ? allProducts
                  .where(
                    (p) => productBelongsToCategory(
                      p,
                      matchedCategory,
                      categories,
                    ),
                  )
                  .toList()
            : categoryFilter != null
            ? allProducts
                  .where(
                    (p) =>
                        normalizeCatalogKey(p.category) ==
                        normalizeCatalogKey(categoryFilter),
                  )
                  .toList()
            : allProducts.toList();

        if (selectedSubcategory != null &&
            selectedSubcategory.trim().isNotEmpty) {
          final target = selectedSubcategory.toLowerCase();
          products = products.where((p) {
            final s = p.subcategory.toLowerCase();
            if (s.isEmpty) return false;
            return s == target || s.contains(target) || target.contains(s);
          }).toList();
        }

        if (searchQuery.isNotEmpty) {
          products = products
              .where(
                (p) =>
                    p.name.toLowerCase().contains(searchQuery) ||
                    p.description.toLowerCase().contains(searchQuery),
              )
              .toList();
        }

        if (priceRange.isActive) {
          products = filterProductsByMarketplacePrice(products, priceRange);
        }

        products = applyProductListFilter(
          products,
          normalizeProductSortFilter(activeFilter),
        );

        // Notify parent about total items available
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onUpdateTotal?.call(products.length);
        });

        final visibleProducts = products.take(visibleCount).toList();

        final summary = _ResultsSummaryCard(
          count: products.length,
          visibleCount: visibleProducts.length,
          category: context.trCategory(categoryFilter ?? 'All'),
          subcategory:
              selectedSubcategory != null &&
                  selectedSubcategory.trim().isNotEmpty
              ? context.trCategory(selectedSubcategory)
              : null,
          filter: context.trFilter(normalizeProductSortFilter(activeFilter)),
        );

        if (products.isEmpty) {
          return [
            SliverToBoxAdapter(child: summary),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 66,
                        color: Colors.grey.shade300,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        searchQuery.isNotEmpty
                            ? (AppLocalizations.of(
                                    context,
                                  )?.noProductsMatchSearch ??
                                  'No products match your search')
                            : (AppLocalizations.of(
                                    context,
                                  )?.noProductsInCategory ??
                                  'No products found here yet'),
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey.shade600,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppLocalizations.of(context)?.tryAnotherCategory ??
                            'Try another category, subcategory, or filter.',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ];
        }

        final List<Widget> slivers = [SliverToBoxAdapter(child: summary)];

        if (viewType == ViewType.rectangle) {
          slivers.add(
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SizedBox(
                      height: 130,
                      child: CategoryProductCard(product: visibleProducts[i]),
                    ),
                  ),
                  childCount: visibleProducts.length,
                ),
              ),
            ),
          );
        } else {
          slivers.add(
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              sliver: SliverGrid(
                gridDelegate: ProductGridMetrics.delegate(
                  context,
                  reservedTop: 300,
                  reservedBottom: 92,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) =>
                      CompactProductCard(product: visibleProducts[i]),
                  childCount: visibleProducts.length,
                ),
              ),
            ),
          );
        }

        // Instagram-style progressive batching indicator & skeleton
        if (visibleCount < products.length) {
          if (isLoadingMore) {
            slivers.addAll(buildCategorySkeletonSlivers(context, viewType, count: 2));
          } else {
            slivers.add(
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  child: Center(
                    child: InkWell(
                      onTap: onLoadMore,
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
                            color: AppColors.emerald200.withValues(alpha: 0.7),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryGreen.withValues(
                                alpha: 0.08,
                              ),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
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
                                color: AppColors.primaryGreen,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Showing ${visibleProducts.length} of ${products.length} • Scroll for next 10',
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
              ),
            );
          }
        } else if (products.length > 10) {
          slivers.add(
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 24,
                        height: 1,
                        color: AppColors.slate200,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'All ${products.length} products loaded',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate400,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 24,
                        height: 1,
                        color: AppColors.slate200,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return slivers;
      },
    );
  }

  static Widget _buildFilterChip(
    BuildContext context,
    WidgetRef ref,
    String label,
    String active, {
    VoidCallback? onFilterTap,
  }) {
    final isSelected = normalizeProductSortFilter(active) == label;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        ref.read(activeFilterProvider.notifier).set(label);
        onFilterTap?.call();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGreen : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : AppColors.borderLight.withValues(alpha: 0.8),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryGreen.withValues(alpha: 0.26),
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        child: Text(
          context.trFilter(label),
          style: GoogleFonts.plusJakartaSans(
            color: isSelected ? Colors.white : AppColors.slate800,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  static IconData _getCategoryIcon(String category) {
    final name = category.toLowerCase();
    if (name.contains('veg')) return Icons.grass_rounded;
    if (name.contains('fruit')) return Icons.apple_rounded;
    if (name.contains('grain') ||
        name.contains('teff') ||
        name.contains('wheat')) {
      return Icons.bakery_dining_rounded;
    }
    if (name.contains('dairy') || name.contains('milk')) {
      return Icons.water_drop_rounded;
    }
    if (name.contains('honey')) return Icons.hive_rounded;
    if (name.contains('spice') || name.contains('herb')) {
      return Icons.spa_rounded;
    }
    return Icons.category_rounded;
  }

  static Widget _buildCategoryAdsSlider(WidgetRef ref) {
    final categoryAds = ref.watch(categoryAdsProvider);
    if (categoryAds.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: AdsSlidingBanner(ads: categoryAds, height: 120),
    );
  }
}

class _ResultsSummaryCard extends StatelessWidget {
  final int count;
  final int visibleCount;
  final String category;
  final String? subcategory;
  final String filter;

  const _ResultsSummaryCard({
    required this.count,
    required this.visibleCount,
    required this.category,
    required this.subcategory,
    required this.filter,
  });

  @override
  Widget build(BuildContext context) {
    final itemsLabel = AppLocalizations.of(context)?.items ?? 'items';
    final countLabel = count > visibleCount
        ? '$count $itemsLabel ($visibleCount shown)'
        : '$count $itemsLabel';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppColors.slate200.withValues(alpha: 0.8),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.emerald50,
                  border: Border.all(
                    color: AppColors.emerald200.withValues(alpha: 0.6),
                  ),
                ),
                child: const Icon(
                  Icons.local_mall_rounded,
                  color: AppColors.emerald700,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      countLabel,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.slate900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subcategory == null || subcategory!.trim().isEmpty
                          ? category
                          : '$category • $subcategory',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emerald100.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: AppColors.emerald200.withValues(alpha: 0.8),
                  ),
                ),
                child: Text(
                  filter,
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.emerald800,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
