import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/core/widgets/shimmer_loading.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_card.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_skeleton.dart';
import '../../data/models/search_models.dart';
import '../providers/search_provider.dart';
import '../widgets/search_filter_bottom_sheet.dart';
import '../widgets/search_suggestion_tile.dart';
import '../widgets/search_history_chips.dart';
import '../widgets/search_empty_state.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String initialQuery;
  final String? initialCategory;

  const SearchScreen({
    super.key,
    this.initialQuery = '',
    this.initialCategory,
  });

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  final ScrollController _scrollController = ScrollController();

  static const List<Map<String, String>> sortOptions = [
    {'value': 'relevance', 'label': 'Most Relevant'},
    {'value': 'newest', 'label': 'Newest Arrivals'},
    {'value': 'price_asc', 'label': 'Price: Low to High'},
    {'value': 'price_desc', 'label': 'Price: High to Low'},
    {'value': 'discount', 'label': 'Biggest Discount'},
  ];

  static const List<String> quickCategories = [
    'All',
    'Vehicles',
    'Property',
    'Phones & Tablets',
    'Electronics',
    'Home, Furniture & Appliances',
    'Fruits',
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _searchFocusNode = FocusNode();

    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(searchNotifierProvider.notifier).initWithQuery(
        widget.initialQuery,
        category: widget.initialCategory,
      );

      if (widget.initialQuery.isEmpty) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_searchFocusNode.hasFocus) {
      _searchFocusNode.unfocus();
    }
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 280) {
      ref.read(searchNotifierProvider.notifier).loadMore();
    }
  }

  void _submitSearch(String query) {
    _searchFocusNode.unfocus();
    _searchController.text = query;
    ref.read(searchNotifierProvider.notifier).submitSearch(overrideQuery: query);
  }

  void _openFilterBottomSheet() {
    _searchFocusNode.unfocus();
    final state = ref.read(searchNotifierProvider);
    SearchFilterBottomSheet.show(
      context,
      currentFilters: state.filters,
      filterOptions: state.filterOptions,
      onApply: (updatedFilters) {
        ref.read(searchNotifierProvider.notifier).applyFilters(updatedFilters);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchNotifierProvider);
    final notifier = ref.read(searchNotifierProvider.notifier);

    // Keep controller in sync if query changed programmatically
    if (_searchController.text != searchState.query && !_searchFocusNode.hasFocus) {
      _searchController.value = TextEditingValue(
        text: searchState.query,
        selection: TextSelection.collapsed(offset: searchState.query.length),
      );
    }

    final activeFilters = searchState.filters.activeFilterCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(66),
        child: Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(8, MediaQuery.of(context).padding.top + 8, 12, 10),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF111827)),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _searchFocusNode.hasFocus ? const Color(0xFF176B3A) : const Color(0xFFE5E7EB),
                      width: _searchFocusNode.hasFocus ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(Icons.search_rounded, size: 20, color: Color(0xFF176B3A)),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _searchFocusNode,
                          textInputAction: TextInputAction.search,
                          cursorColor: const Color(0xFF176B3A),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF111827),
                          ),
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context)?.searchProductsModelsHint ??
                                'Search products, brands, models...',
                            hintStyle: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              color: const Color(0xFF9CA3AF),
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onChanged: notifier.onQueryChanged,
                          onSubmitted: _submitSearch,
                        ),
                      ),
                      if (searchState.isFetchingSuggestions)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF176B3A)),
                            ),
                          ),
                        )
                      else if (_searchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF9CA3AF)),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          onPressed: () {
                            _searchController.clear();
                            notifier.clearQuery();
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Filter Button with Badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Material(
                    color: activeFilters > 0 ? const Color(0xFFE8F5E9) : const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _openFilterBottomSheet,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: activeFilters > 0 ? const Color(0xFF176B3A) : const Color(0xFFE5E7EB),
                          ),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: 20,
                          color: activeFilters > 0 ? const Color(0xFF176B3A) : const Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ),
                  if (activeFilters > 0)
                    Positioned(
                      top: -4,
                      right: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF176B3A),
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                        child: Center(
                          child: Text(
                            '$activeFilters',
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: _buildBody(searchState, notifier),
    );
  }

  Widget _buildBody(SearchState state, SearchNotifier notifier) {
    // 1. Zero-state: empty query and not submitted
    if (state.query.trim().isEmpty && !state.isSubmitted) {
      return SearchHistoryChips(
        recentSearches: state.recentSearches,
        popularSearches: state.popularSearches,
        onSelectSearch: (term) => _submitSearch(term),
        onRemoveRecent: (term) => notifier.removeRecentSearch(term),
        onClearAllRecent: () => notifier.clearRecentSearches(),
        onSelectCategory: (cat) {
          notifier.applyFilters(state.filters.copyWith(category: cat));
          _submitSearch('');
        },
      );
    }

    final showDropdown = _searchFocusNode.hasFocus &&
        state.suggestions.isNotEmpty &&
        !state.isSubmitted &&
        _searchController.text.trim().isNotEmpty;

    return Stack(
      children: [
        // Background: Real-time search results or empty state
        Positioned.fill(
          child: _buildResultsView(state, notifier),
        ),

        // Floating Smart Suggestions Dropdown
        if (showDropdown)
          Positioned(
            top: 4,
            left: 12,
            right: 12,
            child: _buildSuggestionsDropdown(state, notifier),
          ),
      ],
    );
  }

  Widget _buildSuggestionsDropdown(SearchState state, SearchNotifier notifier) {
    return Material(
      elevation: 8,
      shadowColor: Colors.black.withOpacity(0.18),
      borderRadius: BorderRadius.circular(14),
      color: Colors.white,
      child: Container(
        constraints: const BoxConstraints(maxHeight: 280),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 4),
          itemCount: state.suggestions.length,
          separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFF3F4F6)),
          itemBuilder: (context, index) {
            final item = state.suggestions[index];
            return SearchSuggestionTile(
              suggestion: item,
              query: state.query,
              onTap: () {
                _submitSearch(item.text);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildResultsView(SearchState state, SearchNotifier notifier) {
    // Loading State
    if (state.isLoading) {
      return Column(
        children: [
          _buildQuickCategoryBar(state, notifier),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: ProductGridMetrics.delegate(context),
              itemCount: 6,
              itemBuilder: (_, __) => const ShimmerLoading(
                child: HomeProductGridSkeleton(),
              ),
            ),
          ),
        ],
      );
    }

    // Empty State (No matches found)
    if (state.results.isEmpty) {
      return Column(
        children: [
          _buildQuickCategoryBar(state, notifier),
          Expanded(
            child: SearchEmptyState(
              query: state.query,
              hasActiveFilters: state.filters.activeFilterCount > 0,
              onClearFilters: () {
                notifier.applyFilters(const SearchFilterState());
              },
              onClearSearch: () {
                _searchController.clear();
                notifier.clearQuery();
                _searchFocusNode.requestFocus();
              },
            ),
          ),
        ],
      );
    }

    // Results Found
    return Column(
      children: [
        // Category Pills
        _buildQuickCategoryBar(state, notifier),

        // Subheader: Total Count & Sort Dropdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFF0F2F0))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.total == 1
                    ? (AppLocalizations.of(context)?.oneProductFound ?? '1 product found')
                    : (AppLocalizations.of(context)?.nProductsFound(state.total) ??
                        '${state.total} products found'),
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF374151),
                ),
              ),
              _buildSortDropdown(state, notifier),
            ],
          ),
        ),

        // Products Grid
        Expanded(
          child: RefreshIndicator(
            color: const Color(0xFF176B3A),
            onRefresh: () => notifier.refresh(),
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
              gridDelegate: ProductGridMetrics.delegate(context),
              itemCount: state.results.length + (state.isLoadingMore ? 2 : 0),
              itemBuilder: (context, index) {
                if (index >= state.results.length) {
                  return const ShimmerLoading(child: HomeProductGridSkeleton());
                }
                final product = state.results[index];
                return ProductCard(
                  product: product,
                  heroTag: 'search_${product.id}_$index',
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickCategoryBar(SearchState state, SearchNotifier notifier) {
    final activeCat = state.filters.category ?? 'All';

    return Container(
      color: Colors.white,
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: quickCategories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = quickCategories[index];
          final isSelected = activeCat.toLowerCase() == cat.toLowerCase();

          return GestureDetector(
            onTap: () {
              final newCat = cat == 'All' ? null : cat;
              notifier.applyFilters(state.filters.copyWith(
                category: newCat,
                clearCategory: cat == 'All',
              ));
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFE5E7EB),
                ),
              ),
              child: Center(
                child: Text(
                  cat == 'All'
                      ? (AppLocalizations.of(context)?.all ?? 'All')
                      : context.trCategory(cat),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF4B5563),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _localizedSortLabel(BuildContext context, String sortValue) {
    final l10n = AppLocalizations.of(context);
    switch (sortValue) {
      case 'relevance':
        return l10n?.mostRelevant ?? 'Most Relevant';
      case 'newest':
        return l10n?.newestArrivals ?? 'Newest Arrivals';
      case 'price_asc':
        return l10n?.priceLowToHigh ?? 'Price: Low to High';
      case 'price_desc':
        return l10n?.priceHighToLow ?? 'Price: High to Low';
      case 'discount':
        return l10n?.biggestDiscount ?? 'Biggest Discount';
      default:
        return l10n?.mostRelevant ?? 'Most Relevant';
    }
  }

  Widget _buildSortDropdown(SearchState state, SearchNotifier notifier) {
    final currentSort = state.filters.sort;
    final currentLabel = _localizedSortLabel(context, currentSort);

    return PopupMenuButton<String>(
      onSelected: (val) => notifier.setSort(val),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.sort_rounded, size: 16, color: Color(0xFF176B3A)),
          const SizedBox(width: 4),
          Text(
            currentLabel,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF176B3A),
            ),
          ),
          const Icon(Icons.arrow_drop_down_rounded, size: 20, color: Color(0xFF176B3A)),
        ],
      ),
      itemBuilder: (context) {
        return sortOptions.map((opt) {
          final isSelected = opt['value'] == currentSort;
          return PopupMenuItem<String>(
            value: opt['value'],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _localizedSortLabel(context, opt['value']!),
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF176B3A) : const Color(0xFF1F2937),
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_rounded, size: 16, color: Color(0xFF176B3A)),
              ],
            ),
          );
        }).toList();
      },
    );
  }
}
