import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/features/home/data/home_repository.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import '../../data/models/search_models.dart';
import '../../data/services/search_api_service.dart';
import '../../domain/services/search_matching_engine.dart';

class SearchState {
  final String query;
  final SearchFilterState filters;
  final SearchFilterOptions filterOptions;
  final List<Product> results;
  final int total;
  final int page;
  final int totalPages;
  final bool hasMore;
  final bool isLoading;
  final bool isLoadingMore;
  final String? errorMessage;
  final List<SearchSuggestion> suggestions;
  final bool isFetchingSuggestions;
  final List<String> recentSearches;
  final List<String> popularSearches;
  final bool isSubmitted;

  const SearchState({
    this.query = '',
    this.filters = const SearchFilterState(),
    this.filterOptions = const SearchFilterOptions(),
    this.results = const [],
    this.total = 0,
    this.page = 1,
    this.totalPages = 0,
    this.hasMore = false,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.errorMessage,
    this.suggestions = const [],
    this.isFetchingSuggestions = false,
    this.recentSearches = const [],
    this.popularSearches = SearchApiService.defaultPopularSearches,
    this.isSubmitted = false,
  });

  SearchState copyWith({
    String? query,
    SearchFilterState? filters,
    SearchFilterOptions? filterOptions,
    List<Product>? results,
    int? total,
    int? page,
    int? totalPages,
    bool? hasMore,
    bool? isLoading,
    bool? isLoadingMore,
    String? errorMessage,
    bool clearError = false,
    List<SearchSuggestion>? suggestions,
    bool? isFetchingSuggestions,
    List<String>? recentSearches,
    List<String>? popularSearches,
    bool? isSubmitted,
  }) {
    return SearchState(
      query: query ?? this.query,
      filters: filters ?? this.filters,
      filterOptions: filterOptions ?? this.filterOptions,
      results: results ?? this.results,
      total: total ?? this.total,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      suggestions: suggestions ?? this.suggestions,
      isFetchingSuggestions: isFetchingSuggestions ?? this.isFetchingSuggestions,
      recentSearches: recentSearches ?? this.recentSearches,
      popularSearches: popularSearches ?? this.popularSearches,
      isSubmitted: isSubmitted ?? this.isSubmitted,
    );
  }
}

final searchNotifierProvider =
    NotifierProvider<SearchNotifier, SearchState>(SearchNotifier.new);

class SearchNotifier extends Notifier<SearchState> {
  Timer? _debounceTimer;
  late SearchApiService _api;
  List<Product> _allProducts = [];

  @override
  SearchState build() {
    _api = ref.watch(searchApiServiceProvider);
    _loadInitialData();
    return const SearchState();
  }

  void _loadInitialData() {
    Future.microtask(() async {
      try {
        final recent = await _api.getRecentSearches();
        final filterOptions = await _api.getFilterOptions();

        // Preload products from repository / state
        await _ensureProductsLoaded();

        state = state.copyWith(
          recentSearches: recent,
          filterOptions: filterOptions,
        );
      } catch (_) {}
    });
  }

  Future<List<Product>> _ensureProductsLoaded() async {
    if (_allProducts.isNotEmpty) return _allProducts;

    final cachedInState = ref.read(productsProvider).value;
    if (cachedInState != null && cachedInState.isNotEmpty) {
      _allProducts = cachedInState;
      return _allProducts;
    }

    try {
      final fetched = await ref.read(homeRepositoryProvider).fetchProducts();
      if (fetched.isNotEmpty) {
        _allProducts = fetched;
      }
    } catch (_) {}

    return _allProducts;
  }

  void initWithQuery(String query, {String? category}) {
    if (category != null && category.isNotEmpty && category != 'All') {
      state = state.copyWith(
        filters: state.filters.copyWith(category: category),
      );
    }

    if (query.trim().isNotEmpty) {
      state = state.copyWith(query: query.trim());
      submitSearch(overrideQuery: query.trim());
    } else if (category != null && category.isNotEmpty && category != 'All') {
      submitSearch(overrideQuery: '');
    }
  }

  void onQueryChanged(String val) {
    state = state.copyWith(
      query: val,
      isSubmitted: false,
      clearError: true,
    );

    _debounceTimer?.cancel();

    final trimmed = val.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        suggestions: [],
        results: [],
        total: 0,
        isFetchingSuggestions: false,
      );
      return;
    }

    state = state.copyWith(isFetchingSuggestions: true);

    _debounceTimer = Timer(const Duration(milliseconds: 220), () async {
      final products = await _ensureProductsLoaded();

      // Real-time client matching
      final realTimeResults = SearchMatchingEngine.filterAndSort(
        products: products,
        query: trimmed,
        filters: state.filters,
      );

      final suggestions = SearchMatchingEngine.generateSuggestions(
        products,
        trimmed,
        limit: 8,
      );

      if (state.query.trim() == trimmed) {
        state = state.copyWith(
          results: realTimeResults,
          total: realTimeResults.length,
          suggestions: suggestions,
          isFetchingSuggestions: false,
          page: 1,
          hasMore: false,
        );
      }
    });
  }

  Future<void> submitSearch({String? overrideQuery}) async {
    _debounceTimer?.cancel();
    final effectiveQuery = (overrideQuery ?? state.query).trim();

    state = state.copyWith(
      query: effectiveQuery,
      isLoading: true,
      isSubmitted: true,
      clearError: true,
      suggestions: [],
      page: 1,
    );

    if (effectiveQuery.isNotEmpty) {
      await _api.saveRecentSearch(effectiveQuery);
      final recent = await _api.getRecentSearches();
      state = state.copyWith(recentSearches: recent);
    }

    final products = await _ensureProductsLoaded();

    // 1. Compute instant client search from database products
    final localMatches = SearchMatchingEngine.filterAndSort(
      products: products,
      query: effectiveQuery,
      filters: state.filters,
    );

    state = state.copyWith(
      results: localMatches,
      total: localMatches.length,
      page: 1,
      totalPages: 1,
      hasMore: false,
      isLoading: false,
    );

    // 2. Asynchronously try API search endpoint if server is available
    try {
      final apiResult = await _api.search(
        query: effectiveQuery,
        filters: state.filters,
        page: 1,
        limit: 20,
      );

      if (apiResult.products.isNotEmpty) {
        state = state.copyWith(
          results: apiResult.products,
          total: apiResult.total,
          page: apiResult.page,
          totalPages: apiResult.totalPages,
          hasMore: apiResult.hasMore,
        );
      }
    } catch (_) {
      // Fallback already populated with localMatches, so user seamlessly gets results
    }
  }

  Future<void> loadMore() async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;

    state = state.copyWith(isLoadingMore: true);
    final nextPage = state.page + 1;

    try {
      final resultPage = await _api.search(
        query: state.query,
        filters: state.filters,
        page: nextPage,
        limit: 20,
      );

      state = state.copyWith(
        results: [...state.results, ...resultPage.products],
        total: resultPage.total,
        page: resultPage.page,
        totalPages: resultPage.totalPages,
        hasMore: resultPage.hasMore,
        isLoadingMore: false,
      );
    } catch (e) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void applyFilters(SearchFilterState newFilters) {
    state = state.copyWith(filters: newFilters);
    if (newFilters.category != null) {
      _api.getFilterOptions(category: newFilters.category).then((opts) {
        state = state.copyWith(filterOptions: opts);
      }).catchError((_) {});
    }
    submitSearch();
  }

  void setSort(String sort) {
    if (state.filters.sort == sort) return;
    state = state.copyWith(
      filters: state.filters.copyWith(sort: sort),
    );
    submitSearch();
  }

  void clearQuery() {
    _debounceTimer?.cancel();
    state = state.copyWith(
      query: '',
      isSubmitted: false,
      suggestions: [],
      results: [],
      total: 0,
      clearError: true,
    );
  }

  Future<void> removeRecentSearch(String term) async {
    await _api.removeRecentSearch(term);
    final recent = await _api.getRecentSearches();
    state = state.copyWith(recentSearches: recent);
  }

  Future<void> clearRecentSearches() async {
    await _api.clearRecentSearches();
    state = state.copyWith(recentSearches: []);
  }

  Future<void> refresh() async {
    _allProducts.clear();
    await _ensureProductsLoaded();
    await submitSearch();
  }
}
