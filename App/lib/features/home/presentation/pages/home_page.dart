import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/widgets/language_toggle_button.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_price_filter.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/pages/category_page.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/category_provider.dart';
import 'package:ecommerce_app_1/features/cart/presentation/providers/cart_provider.dart';
import 'package:ecommerce_app_1/features/cart/presentation/screens/cart_gatekeeper_screen.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/chat_gatekeeper_screen.dart';
import 'package:ecommerce_app_1/features/profile/presentation/screens/auth_gatekeeper_screen.dart';
import 'package:ecommerce_app_1/features/saved/presentation/screens/saved_screen.dart';
import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/bottom_nav_visibility_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/price_range_filter_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_card.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_skeleton.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_detail.dart';
import 'package:ecommerce_app_1/features/search/presentation/screens/search_screen.dart';
import 'package:ecommerce_app_1/core/widgets/sliding_marketplace_bottom_nav.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final PageController _bannerController = PageController();
  final ScrollController _homeScrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  int _currentBannerPage = 0;
  Timer? _bannerTimer;
  bool _showBackToTop = false;
  int _homeVisibleCount = 10;
  bool _homeIsLoadingMore = false;
  bool _isHeaderScrolled = false;

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
    _homeScrollController.addListener(_onHomeScroll);
    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.invalidate(categoriesProvider);
      ref.read(categoriesProvider.future);
    });
  }

  void _onHomeScroll() {
    if (!_homeScrollController.hasClients) return;

    final isScrolled = _homeScrollController.offset > 4;
    if (isScrolled != _isHeaderScrolled) {
      setState(() => _isHeaderScrolled = isScrolled);
    }

    if (_homeScrollController.offset > 240 && !_showBackToTop) {
      setState(() => _showBackToTop = true);
    } else if (_homeScrollController.offset <= 240 && _showBackToTop) {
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
    await Future.delayed(const Duration(milliseconds: 250));
    if (mounted) {
      setState(() {
        _homeVisibleCount += 10;
        _homeIsLoadingMore = false;
      });
    }
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_bannerController.hasClients) {
        _currentBannerPage = (_currentBannerPage + 1) % 5;
        _bannerController.animateToPage(
          _currentBannerPage,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _homeScrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _refreshHome() async {
    setState(() {
      _homeVisibleCount = 10;
    });
    ref.invalidate(categoriesProvider);
    await Future.wait([
      ref.read(productsProvider.notifier).refresh(),
      ref.read(promotionsProvider.notifier).refresh(),
      ref.read(categoriesProvider.future),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(bottomNavIndexProvider);
    final bottomNavVisible = ref.watch(bottomNavVisibleProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F7F1),
      appBar: null,
      body: MarketplaceScrollBottomNavListener(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: _buildBodyContent(selectedIndex),
            ),
            if (selectedIndex == 0 && _showBackToTop)
              _buildScrollToTopButton(bottomNavVisible),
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
        return _buildHomeContent();
      case 1:
        return const CategoryPage();
      case 2:
        return const SavedScreen();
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
    return Positioned(
      bottom: bottomNavVisible ? navHeight + 14 : 20,
      right: 18,
      child: GestureDetector(
        onTap: () {
          _homeScrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 600),
            curve: Curves.fastOutSlowIn,
          );
        },
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF176B3A),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF176B3A).withValues(alpha: 0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_upward_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    final categoriesAsync = ref.watch(categoriesProvider);
    final filteredProducts = ref.watch(filteredProductsProvider);
    final productsAsync = ref.watch(productsProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final cartItems = ref.watch(cartProvider);
    final cartCount = cartItems.length;

    final moreProducts = (selectedCategory == 'All' || selectedCategory.isEmpty)
        ? (filteredProducts.length > 3
            ? filteredProducts.sublist(3)
            : filteredProducts)
        : filteredProducts;

    return Column(
      children: [
        // ── Sticky Header: Logo, Language, Cart, Bell & Search Bar ──
        _buildStickyTopHeader(cartCount),

        // ── Scrollable Content below the Sticky Header ──
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshHome,
            color: const Color(0xFF176B3A),
            backgroundColor: Colors.white,
            child: CustomScrollView(
              controller: _homeScrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                // ── 3. Expanded Hero Banner (Carousel) ──
                SliverToBoxAdapter(
                  child: _buildApprovedHeroBanner(),
                ),

          // ── 5. Harvest Categories Section ──
          SliverToBoxAdapter(
            child: categoriesAsync.when(
              data: (cats) => _buildHarvestCategoriesSection(cats),
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF176B3A),
                    ),
                  ),
                ),
              ),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // ── 6. Popular Products Section (Horizontal Showcase) ──
          SliverToBoxAdapter(
            child: _buildPopularProductsSection(filteredProducts, productsAsync),
          ),

          // ── 7. More to Explore Section (Header) ──
          SliverToBoxAdapter(
            child: _buildMoreToExploreHeader(),
          ),

          // Category Filters for More to Explore
          SliverToBoxAdapter(
            child: _buildMoreToExploreCategoryChips(
              categoriesAsync.value ?? [],
              selectedCategory,
            ),
          ),

          // Responsive Product Grid
          if (moreProducts.isEmpty)
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                alignment: Alignment.center,
                child: Column(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 48,
                      color: Color(0xFF9CA3AF),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context)?.noProductsInCategory ??
                          'No products found in this category',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton(
                      onPressed: () {
                        ref.read(selectedCategoryProvider.notifier).set('All');
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFE8F5E9),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        AppLocalizations.of(context)?.viewAllProducts ??
                            'View All Products',
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF176B3A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = moreProducts[index];
                    return ProductCard(
                      product: product,
                      heroTag: 'feed_${product.id}_$index',
                    );
                  },
                  childCount: moreProducts.length.clamp(0, _homeVisibleCount),
                ),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _getGridCrossAxisCount(context),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 14,
                  childAspectRatio: _getGridChildAspectRatio(context),
                ),
              ),
            ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
    ),
  ),
],
);
  }

  // ═══════════════════════════════════════════════════════════
  // STICKY TOP HEADER (Logo + Language Pill + Cart + Bell + Search Bar)
  // ═══════════════════════════════════════════════════════════
  Widget _buildStickyTopHeader(int cartCount) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F7F1),
        border: Border(
          bottom: BorderSide(
            color: _isHeaderScrolled ? const Color(0xFFE2EBE3) : Colors.transparent,
            width: 1,
          ),
        ),
        boxShadow: _isHeaderScrolled
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildApprovedHeader(cartCount),
          _buildApprovedSearchBar(),
        ],
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 1. TOP HEADER (Logo + Language Pill + Cart + Bell)
  // ═══════════════════════════════════════════════════════════
  Widget _buildApprovedHeader(int cartCount) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 4,
        16,
        4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo (Left) - cropped/scaled with BoxFit.cover to trim outer padding
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 56,
              height: 52,
              child: Transform.scale(
                scale: 1.4,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 56,
                  height: 52,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Spacer(),

          // Language Pill (🌐 EN v)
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

          // Notification Bell Icon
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
  Widget _buildApprovedSearchBar() {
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
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SearchScreen(initialQuery: _searchController.text),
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
  // 3. EXPANDED PROMOTIONAL HERO BANNER CAROUSEL
  // ═══════════════════════════════════════════════════════════
  Widget _buildApprovedHeroBanner() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final bool isDesktop = screenWidth >= 600;
        // ~3:1 ratio on desktop/tablet, prominent and balanced responsive height on mobile
        final double bannerHeight = isDesktop
            ? (screenWidth / 3.0).clamp(210.0, 290.0)
            : 192.0;

        return Column(
          children: [
            Container(
              margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
              height: bannerHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFE2EBE3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: PageView.builder(
                  controller: _bannerController,
                  itemCount: _heroBannerSlides.length,
                  onPageChanged: (page) =>
                      setState(() => _currentBannerPage = page),
                  itemBuilder: (context, index) {
                    final item = _heroBannerSlides[index];
                    return _buildHeroSlide(item, bannerHeight, isDesktop, screenWidth);
                  },
                ),
              ),
            ),
            const SizedBox(height: 7),
            // 5 Subtle Indicator Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_heroBannerSlides.length, (index) {
                final isActive = index == _currentBannerPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: isActive ? 18 : 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFF176B3A)
                        : const Color(0xFFD1D5DB),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                );
              }),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeroSlide(
    _HeroBannerSlideData item,
    double bannerHeight,
    bool isDesktop,
    double screenWidth,
  ) {
    final double textMaxWidth = isDesktop
        ? screenWidth * 0.44
        : (screenWidth - 28) * 0.52;

    return GestureDetector(
      onTap: () => _handleBannerNavigation(item),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Promotional Background Photo (Preserving original natural colors & vibrant photography)
          Image.asset(
            item.asset,
            fit: BoxFit.cover,
            alignment: item.imageAlignment,
            errorBuilder: (_, __, ___) => Container(
              color: const Color(0xFFE8F5E9),
              child: const Center(
                child: Icon(Icons.image_outlined, size: 40, color: Color(0xFF176B3A)),
              ),
            ),
          ),

          // 2. Ultra-soft, subtle gradient (decreased white cast to keep natural green colors rich & vibrant)
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.white.withValues(alpha: 0.52),
                  Colors.white.withValues(alpha: 0.32),
                  Colors.white.withValues(alpha: 0.08),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.22, 0.40, 0.54],
              ),
            ),
          ),

          // 3. Banner Content (Refined Headline, Subtitle, and Sleek CTA)
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 26 : 18,
              14,
              isDesktop ? 24 : 14,
              14,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: textMaxWidth),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    // Headline: Bold Forest Green (#176B3A), refined typography & line spacing
                    Text(
                      _localizedSlideTitle(context, item),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: isDesktop ? 22.0 : 18.0,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF176B3A),
                        letterSpacing: -0.3,
                        height: 1.16,
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.95),
                            blurRadius: 6,
                            offset: const Offset(0, 1),
                          ),
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.70),
                            blurRadius: 14,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Subtitle: Clean dark-gray (#202B25) typography
                    Text(
                      _localizedSlideSubtitle(context, item),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: isDesktop ? 12.0 : 11.0,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF202B25),
                        letterSpacing: 0.1,
                        height: 1.25,
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.95),
                            blurRadius: 5,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 11),

                    // CTA: Redesigned Shop Now button with forest green, white text, subtle hover & simple arrow
                    _HeroCtaButton(
                      onTap: () => _handleBannerNavigation(item),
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

  void _handleBannerNavigation(_HeroBannerSlideData item) {
    HapticFeedback.selectionClick();
    ref.read(selectedCategoryProvider.notifier).set(item.targetCategory);
    ref.read(selectedSidebarIndexProvider.notifier).set(item.categoryIndex);
    ref.read(selectedSubcategoryProvider.notifier).set(null);
    ref.read(bottomNavIndexProvider.notifier).set(1);
  }

  // ═══════════════════════════════════════════════════════════
  // 5. HARVEST CATEGORIES SECTION
  // ═══════════════════════════════════════════════════════════
  Widget _buildHarvestCategoriesSection(List<CategoryModel> categories) {
    // 4 prominent categories as shown in the approved design
    final displayCategories = <_CategoryDisplayItem>[
      const _CategoryDisplayItem(
        title: 'Vehicles',
        assetFallback: 'assets/images/categories/cat_vehicles.png',
      ),
      const _CategoryDisplayItem(
        title: 'Home & Furniture',
        assetFallback: 'assets/images/categories/cat_furniture.png',
      ),
      const _CategoryDisplayItem(
        title: 'Electronics',
        assetFallback: 'assets/images/categories/cat_electronics.png',
      ),
      const _CategoryDisplayItem(
        title: 'Fruits',
        assetFallback: 'assets/images/categories/cat_fruits.png',
      ),
    ];

    // Map network images from backend if available
    for (int i = 0; i < displayCategories.length; i++) {
      final match = categories.firstWhere(
        (c) => c.title.toLowerCase().contains(
              displayCategories[i].title.toLowerCase().split(' ')[0],
            ),
        orElse: () => CategoryModel(id: '', title: '', image: ''),
      );
      if (match.image != null && match.image!.isNotEmpty) {
        displayCategories[i] = _CategoryDisplayItem(
          title: displayCategories[i].title,
          assetFallback: displayCategories[i].assetFallback,
          networkUrl: match.image,
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: const Color(0xFF176B3A),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppLocalizations.of(context)?.harvestCategories ?? 'Harvest Categories',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => ref.read(bottomNavIndexProvider.notifier).set(1),
                child: Row(
                  children: [
                    Text(
                      AppLocalizations.of(context)?.seeAll ?? 'See All',
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF176B3A),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: Color(0xFF176B3A),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 116,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: displayCategories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final cat = displayCategories[index];
              return GestureDetector(
                onTap: () {
                  ref.read(selectedCategoryProvider.notifier).set(cat.title);
                  setState(() => _homeVisibleCount = 10);
                },
                child: Container(
                  width: 102,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFE2EBE3),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(14),
                        ),
                        child: cat.networkUrl != null
                            ? ImageHelper.buildNetworkImage(
                                url: cat.networkUrl!,
                                height: 72,
                                width: 102,
                                fit: BoxFit.cover,
                              )
                            : Image.asset(
                                cat.assetFallback,
                                height: 72,
                                width: 102,
                                fit: BoxFit.cover,
                              ),
                      ),
                      Expanded(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              context.trCategory(cat.title),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF1F2937),
                                height: 1.1,
                              ),
                            ),
                          ),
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
  }

  // ═══════════════════════════════════════════════════════════
  // 6. POPULAR PRODUCTS SECTION
  // ═══════════════════════════════════════════════════════════
  Widget _buildPopularProductsSection(
    List<Product> filteredProducts,
    AsyncValue<List<Product>> productsAsync,
  ) {
    if (productsAsync.isLoading && !productsAsync.hasValue) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: HomeProductsFeedSkeleton(count: 3),
      );
    }

    if (filteredProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    final popularList = filteredProducts.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: const Color(0xFF176B3A),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)?.popularProducts ?? 'Popular Products',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF111827),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 256,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: popularList.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = popularList[index];
              return _buildPopularProductCard(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularProductCard(Product product) {
    final wishlist = ref.watch(savedProductsProvider);
    final isSaved = wishlist.any((p) => p.id == product.id);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(
            product: product,
            heroTag: 'pop_${product.id}',
          ),
        ),
      ),
      child: Container(
        width: 154,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE2EBE3),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with Discount Badge & Wishlist Heart
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(14),
                  ),
                  child: ImageHelper.buildNetworkImage(
                    url: product.image,
                    width: 154,
                    height: 122,
                    fit: BoxFit.cover,
                  ),
                ),
                // Discount Pill
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF176B3A),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      product.discountPercentage.isNotEmpty
                          ? '-${product.discountPercentage}'
                          : '-15%',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                // Wishlist Heart Circle
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      ref
                          .read(savedProductsProvider.notifier)
                          .toggleWishlist(product);
                      final l10n = AppLocalizations.of(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isSaved
                              ? (l10n?.removedFromSaved ?? 'Removed from wishlist')
                              : (l10n?.addedToSaved ?? 'Saved to wishlist')),
                          duration: const Duration(seconds: 1),
                          backgroundColor: const Color(0xFF176B3A),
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
                        isSaved
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 16,
                        color: isSaved ? Colors.red : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Product Details
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                color: const Color(0xFF176B3A),
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Add to cart button
                      GestureDetector(
                        onTap: () {
                          ref.read(cartProvider.notifier).addToCart(product, 1);
                          final l10n = AppLocalizations.of(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n?.addedToCart ?? 'Added to cart'),
                              duration: const Duration(seconds: 1),
                              backgroundColor: const Color(0xFF176B3A),
                              behavior: SnackBarBehavior.floating,
                              margin: const EdgeInsets.all(20),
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
                            color: Color(0xFF176B3A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 7. MORE TO EXPLORE SECTION (Header + Filters + Responsive Grid)
  // ═══════════════════════════════════════════════════════════
  Widget _buildMoreToExploreHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFF176B3A),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)?.moreToExplore ?? 'More to Explore',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF111827),
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => ref.read(bottomNavIndexProvider.notifier).set(1),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppLocalizations.of(context)?.seeAll ?? 'See All',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF176B3A),
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: Color(0xFF176B3A),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreToExploreCategoryChips(
    List<CategoryModel> categories,
    String selectedCategory,
  ) {
    final chipList = <String>['All'];
    for (final c in categories) {
      final title = c.title.trim();
      if (title.isNotEmpty && !chipList.contains(title)) {
        chipList.add(title);
      }
    }
    // Standard categories fallback if empty or missing common ones
    final defaults = [
      'Agriculture',
      'Home & Furniture',
      'Electronics',
      'Fruits',
      'Vehicles',
      'Property'
    ];
    for (final def in defaults) {
      if (!chipList.contains(def)) {
        chipList.add(def);
      }
    }

    return Container(
      height: 38,
      margin: const EdgeInsets.only(bottom: 14),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: chipList.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final catName = chipList[index];
          final isSelected = (catName == 'All' &&
                  (selectedCategory == 'All' || selectedCategory.isEmpty)) ||
              selectedCategory.trim().toLowerCase() ==
                  catName.trim().toLowerCase();

          return GestureDetector(
            onTap: () {
              ref.read(selectedCategoryProvider.notifier).set(catName);
              setState(() => _homeVisibleCount = 10);
            },
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: catName == 'All' ? 18 : 14,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF176B3A) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: isSelected
                    ? null
                    : Border.all(
                        color: const Color(0xFFE5E7EB),
                        width: 1,
                      ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: const Color(0xFF176B3A).withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (catName != 'All') ...[
                    _getCategoryChipIcon(catName, isSelected),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    catName == 'All'
                        ? (AppLocalizations.of(context)?.all ?? 'All')
                        : context.trCategory(catName),
                    style: GoogleFonts.plusJakartaSans(
                      color: isSelected ? Colors.white : const Color(0xFF374151),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _getCategoryChipIcon(String name, bool isSelected) {
    final lower = name.toLowerCase();
    IconData iconData;
    if (lower.contains('agri')) {
      iconData = Icons.eco_outlined;
    } else if (lower.contains('furn') || lower.contains('home')) {
      iconData = Icons.chair_outlined;
    } else if (lower.contains('elect')) {
      iconData = Icons.devices_outlined;
    } else if (lower.contains('fruit')) {
      iconData = Icons.apple_outlined;
    } else if (lower.contains('vehic')) {
      iconData = Icons.directions_car_outlined;
    } else if (lower.contains('prop')) {
      iconData = Icons.apartment_outlined;
    } else {
      iconData = Icons.category_outlined;
    }
    return Icon(
      iconData,
      size: 15,
      color: isSelected ? Colors.white : const Color(0xFF176B3A),
    );
  }

  int _getGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 5;
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  double _getGridChildAspectRatio(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 0.76;
    if (width >= 900) return 0.74;
    if (width >= 600) return 0.72;
    return 0.70;
  }

  String _localizedSlideTitle(BuildContext context, _HeroBannerSlideData item) {
    final l10n = AppLocalizations.of(context);
    switch (item.position) {
      case 1:
        return l10n?.heroSlide1Title ?? item.title;
      case 2:
        return l10n?.heroSlide2Title ?? item.title;
      case 3:
        return l10n?.heroSlide3Title ?? item.title;
      case 4:
        return l10n?.heroSlide4Title ?? item.title;
      case 5:
        return l10n?.heroSlide5Title ?? item.title;
      default:
        return item.title;
    }
  }

  String _localizedSlideSubtitle(BuildContext context, _HeroBannerSlideData item) {
    final l10n = AppLocalizations.of(context);
    switch (item.position) {
      case 1:
        return l10n?.heroSlide1Subtitle ?? item.subtitle;
      case 2:
        return l10n?.heroSlide2Subtitle ?? item.subtitle;
      case 3:
        return l10n?.heroSlide3Subtitle ?? item.subtitle;
      case 4:
        return l10n?.heroSlide4Subtitle ?? item.subtitle;
      case 5:
        return l10n?.heroSlide5Subtitle ?? item.subtitle;
      default:
        return item.subtitle;
    }
  }
}

class _CategoryDisplayItem {
  final String title;
  final String assetFallback;
  final String? networkUrl;

  const _CategoryDisplayItem({
    required this.title,
    required this.assetFallback,
    this.networkUrl,
  });
}

class _HeroBannerSlideData {
  final int position;
  final String categoryName;
  final String title;
  final String subtitle;
  final String asset;
  final String targetCategory;
  final int categoryIndex;
  final Alignment imageAlignment;

  const _HeroBannerSlideData({
    required this.position,
    required this.categoryName,
    required this.title,
    required this.subtitle,
    required this.asset,
    required this.targetCategory,
    required this.categoryIndex,
    this.imageAlignment = Alignment.centerRight,
  });
}

const List<_HeroBannerSlideData> _heroBannerSlides = [
  _HeroBannerSlideData(
    position: 1,
    categoryName: 'Fresh produce',
    title: 'Fresh & Quality\nProducts',
    subtitle: 'From Africa to Your Home',
    asset: 'assets/images/hero_fresh_produce.jpg',
    targetCategory: 'Fruits',
    categoryIndex: 5,
    imageAlignment: Alignment(1.0, 0.1),
  ),
  _HeroBannerSlideData(
    position: 2,
    categoryName: 'Vehicles',
    title: 'Find Your Next\nVehicle',
    subtitle: 'Cars, Trucks & Motorbikes',
    asset: 'assets/images/hero_vehicles.jpg',
    targetCategory: 'Vehicles',
    categoryIndex: 0,
    imageAlignment: Alignment(0.65, 0.12),
  ),
  _HeroBannerSlideData(
    position: 3,
    categoryName: 'Electronics',
    title: 'Technology Made\nAccessible',
    subtitle: 'Smartphones, Laptops & More',
    asset: 'assets/images/hero_electronics.jpg',
    targetCategory: 'Electronics',
    categoryIndex: 3,
    imageAlignment: Alignment(0.75, -0.05),
  ),
  _HeroBannerSlideData(
    position: 4,
    categoryName: 'Furniture',
    title: 'Make Your Home\nBetter',
    subtitle: 'Modern Furniture & Living',
    asset: 'assets/images/hero_furniture.jpg',
    targetCategory: 'Home & Furniture',
    categoryIndex: 4,
    imageAlignment: Alignment(0.65, -0.22),
  ),
  _HeroBannerSlideData(
    position: 5,
    categoryName: 'Property',
    title: 'Discover Your\nNext Property',
    subtitle: 'Warehouses, Land & Homes',
    asset: 'assets/images/hero_property.jpg',
    targetCategory: 'Property',
    categoryIndex: 1,
    imageAlignment: Alignment(0.55, -0.42),
  ),
];

class _HeroCtaButton extends StatefulWidget {
  final VoidCallback onTap;

  const _HeroCtaButton({required this.onTap});

  @override
  State<_HeroCtaButton> createState() => _HeroCtaButtonState();
}

class _HeroCtaButtonState extends State<_HeroCtaButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
          decoration: BoxDecoration(
            color: _isHovered
                ? const Color(0xFF13572E)
                : const Color(0xFF176B3A),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF176B3A).withValues(alpha: _isHovered ? 0.36 : 0.20),
                blurRadius: _isHovered ? 8 : 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppLocalizations.of(context)?.shopNow ?? 'Shop Now',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(width: 4),
              AnimatedSlide(
                duration: const Duration(milliseconds: 180),
                offset: _isHovered ? const Offset(0.18, 0) : Offset.zero,
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 13,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
