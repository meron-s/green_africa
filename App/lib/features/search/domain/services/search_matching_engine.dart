import 'dart:math';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import '../../data/models/search_models.dart';

class SearchMatchResult {
  final Product product;
  final int score;

  const SearchMatchResult({required this.product, required this.score});
}

class SearchMatchingEngine {
  SearchMatchingEngine._();

  /// Calculates Levenshtein distance between two strings
  static int levenshtein(String s, String t) {
    if (s == t) return 0;
    if (s.isEmpty) return t.length;
    if (t.isEmpty) return s.length;

    List<int> v0 = List<int>.generate(t.length + 1, (i) => i);
    List<int> v1 = List<int>.filled(t.length + 1, 0);

    for (int i = 0; i < s.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < t.length; j++) {
        final cost = (s.codeUnitAt(i) == t.codeUnitAt(j)) ? 0 : 1;
        v1[j + 1] = min(v1[j] + 1, min(v0[j + 1] + 1, v0[j] + cost));
      }
      for (int j = 0; j <= t.length; j++) {
        v0[j] = v1[j];
      }
    }
    return v1[t.length];
  }

  /// Check if candidate string fuzzy-matches token with typo tolerance
  static bool isFuzzyMatch(String token, String candidate) {
    if (candidate.contains(token)) return true;
    if (token.length < 4) return false;

    // Check individual candidate words
    final candidateWords = candidate.split(RegExp(r'\s+'));
    for (final word in candidateWords) {
      if (word.isEmpty) continue;
      if (word.startsWith(token) || token.startsWith(word)) return true;

      final maxAllowedDist = token.length >= 7 ? 2 : 1;
      if ((word.length - token.length).abs() <= maxAllowedDist) {
        if (levenshtein(token, word) <= maxAllowedDist) {
          return true;
        }
      }
    }
    return false;
  }

  /// Normalizes a string for searching (lowercased, trims, strips extra spaces)
  static String normalize(String input) {
    return input.toLowerCase().replaceAll(RegExp(r'[^\w\s\d]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Evaluates product relevance against query
  static int scoreProduct(Product product, String rawQuery) {
    final query = normalize(rawQuery);
    if (query.isEmpty) return 10;

    final tokens = query.split(' ').where((t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) return 0;

    final titleNorm = normalize(product.title);
    final brandNorm = normalize(product.effectiveBrand);
    final catNorm = normalize(product.category);
    final subCatNorm = normalize(product.subcategory);
    final descNorm = normalize(product.description.replaceAll(RegExp(r'<[^>]*>'), ' '));

    final attrsText = normalize(product.attributes.entries.map((e) => '${e.key} ${e.value}').join(' '));
    final storeNorm = normalize(product.attributes['storeName']?.toString() ?? '');
    final adminNorm = normalize(product.adminName);

    int score = 0;

    // Full query matches
    if (titleNorm == query) {
      score += 200;
    } else if (titleNorm.startsWith(query)) {
      score += 120;
    } else if (titleNorm.contains(query)) {
      score += 90;
    }

    if (brandNorm.isNotEmpty && (brandNorm == query || brandNorm.contains(query))) {
      score += 60;
    }

    if (catNorm.contains(query) || subCatNorm.contains(query)) {
      score += 40;
    }

    // Token-level matching (order-independent)
    int tokensMatchedInTitle = 0;
    int tokensMatchedOverall = 0;

    for (final token in tokens) {
      bool matchedToken = false;

      if (titleNorm.contains(token)) {
        score += 45;
        tokensMatchedInTitle++;
        matchedToken = true;
      } else if (isFuzzyMatch(token, titleNorm)) {
        score += 25;
        tokensMatchedInTitle++;
        matchedToken = true;
      }

      if (brandNorm.contains(token)) {
        score += 35;
        matchedToken = true;
      }

      if (catNorm.contains(token) || subCatNorm.contains(token)) {
        score += 25;
        matchedToken = true;
      }

      if (attrsText.contains(token)) {
        score += 20;
        matchedToken = true;
      } else if (isFuzzyMatch(token, attrsText)) {
        score += 12;
        matchedToken = true;
      }

      if (storeNorm.contains(token) || adminNorm.contains(token)) {
        score += 15;
        matchedToken = true;
      }

      if (descNorm.contains(token)) {
        score += 10;
        matchedToken = true;
      }

      if (matchedToken) {
        tokensMatchedOverall++;
      }
    }

    // If query has multiple tokens, penalize heavily if not all tokens matched
    if (tokens.length > 1) {
      if (tokensMatchedOverall < tokens.length) {
        // Not all tokens matched anywhere
        return 0;
      }
      if (tokensMatchedInTitle == tokens.length) {
        score += 50; // Bonus: every token was in the title
      }
    } else {
      if (tokensMatchedOverall == 0) {
        return 0;
      }
    }

    // Tie breakers
    final oldP = product.oldPrice ?? 0.0;
    if (oldP > product.price && oldP > 0) {
      score += 3;
    }
    if (product.quantity > 0) {
      score += 5;
    }

    return score;
  }

  /// Filters and ranks products according to query, filters, and sort options
  static List<Product> filterAndSort({
    required List<Product> products,
    String query = '',
    SearchFilterState filters = const SearchFilterState(),
  }) {
    final rawQ = query.trim();

    final matched = <SearchMatchResult>[];

    for (final p in products) {
      // 1. Category Filter
      if (filters.category != null && filters.category!.isNotEmpty && filters.category != 'All') {
        if (p.category.toLowerCase().trim() != filters.category!.toLowerCase().trim()) {
          continue;
        }
      }

      // 2. Subcategory Filter
      if (filters.subcategory != null && filters.subcategory!.isNotEmpty && filters.subcategory != 'All') {
        if (p.subcategory.toLowerCase().trim() != filters.subcategory!.toLowerCase().trim()) {
          continue;
        }
      }

      // 3. Price Filter
      if (filters.minPrice != null && p.price < filters.minPrice!) {
        continue;
      }
      if (filters.maxPrice != null && filters.maxPrice! > 0 && p.price > filters.maxPrice!) {
        continue;
      }

      // 4. In Stock Filter
      if (filters.inStock == true && p.quantity <= 0) {
        continue;
      }

      // 5. Brand Filter
      if (filters.brand != null && filters.brand!.isNotEmpty) {
        final brandNorm = p.effectiveBrand.toLowerCase();
        if (!brandNorm.contains(filters.brand!.toLowerCase().trim())) {
          continue;
        }
      }

      // 6. Condition Filter
      if (filters.condition != null && filters.condition!.isNotEmpty) {
        final condNorm = (p.attributes['condition'] ?? '').toString().toLowerCase();
        if (!condNorm.contains(filters.condition!.toLowerCase().trim())) {
          continue;
        }
      }

      // 7. Location Filter
      if (filters.location != null && filters.location!.isNotEmpty) {
        final locNorm = (p.attributes['location'] ?? '').toString().toLowerCase();
        if (!locNorm.contains(filters.location!.toLowerCase().trim())) {
          continue;
        }
      }

      // Query Scoring
      if (rawQ.isEmpty) {
        matched.add(SearchMatchResult(product: p, score: 10));
      } else {
        final score = scoreProduct(p, rawQ);
        if (score > 0) {
          matched.add(SearchMatchResult(product: p, score: score));
        }
      }
    }

    // Sorting
    switch (filters.sort) {
      case 'newest':
        matched.sort((a, b) => (b.product.createdAt ?? DateTime(2000)).compareTo(a.product.createdAt ?? DateTime(2000)));
        break;
      case 'price_asc':
        matched.sort((a, b) => a.product.price.compareTo(b.product.price));
        break;
      case 'price_desc':
        matched.sort((a, b) => b.product.price.compareTo(a.product.price));
        break;
      case 'discount':
        matched.sort((a, b) {
          final oldA = a.product.oldPrice ?? 0.0;
          final oldB = b.product.oldPrice ?? 0.0;
          final discA = oldA > a.product.price
              ? ((oldA - a.product.price) / oldA)
              : 0.0;
          final discB = oldB > b.product.price
              ? ((oldB - b.product.price) / oldB)
              : 0.0;
          return discB.compareTo(discA);
        });
        break;
      case 'relevance':
      default:
        if (rawQ.isNotEmpty) {
          matched.sort((a, b) {
            final cmp = b.score.compareTo(a.score);
            if (cmp != 0) return cmp;
            final dateA = a.product.createdAt ?? DateTime(2000);
            final dateB = b.product.createdAt ?? DateTime(2000);
            return dateB.compareTo(dateA);
          });
        } else {
          matched.sort((a, b) {
            final dateA = a.product.createdAt ?? DateTime(2000);
            final dateB = b.product.createdAt ?? DateTime(2000);
            return dateB.compareTo(dateA);
          });
        }
        break;
    }

    return matched.map((m) => m.product).toList();
  }

  /// Generate intelligent search suggestions from product catalog
  static List<SearchSuggestion> generateSuggestions(List<Product> products, String query, {int limit = 8}) {
    final rawQ = query.trim();
    if (rawQ.isEmpty) return [];

    final qNorm = normalize(rawQ);
    final ranked = filterAndSort(products: products, query: rawQ);

    final suggestions = <SearchSuggestion>[];
    final seen = <String>{};

    for (final p in ranked) {
      final titleKey = p.title.toLowerCase().trim();
      if (!seen.contains(titleKey)) {
        seen.add(titleKey);
        suggestions.add(SearchSuggestion(
          type: 'product',
          id: p.id,
          text: p.title,
          category: p.category,
          brand: p.effectiveBrand,
          price: p.price,
          image: p.image,
        ));
      }

      // Also suggest brand if it matches query and not already present
      final brandKey = p.effectiveBrand.toLowerCase().trim();
      if (brandKey.isNotEmpty && brandKey.contains(qNorm) && !seen.contains('brand:$brandKey')) {
        seen.add('brand:$brandKey');
        suggestions.add(SearchSuggestion(
          type: 'brand',
          text: p.effectiveBrand,
          category: p.category,
        ));
      }

      if (suggestions.length >= limit) break;
    }

    return suggestions;
  }
}
