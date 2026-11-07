import 'package:ecommerce_app_1/core/utils/catalog_subcategory_filter.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/price_range_filter_provider.dart';

/// Sort options shown in Home search filter + Categories chips.
const marketplaceProductSortOptions = [
  'Newest',
  'Lowest Price',
  'Highest Price',
  'A-Z',
];

const marketplaceProductSortDefault = 'Newest';

/// Back-compat alias for home toolbar import.
const homePriceFilterOptions = marketplaceProductSortOptions;

String normalizeProductSortFilter(String filter) {
  switch (filter.trim()) {
    case 'Popular':
    case 'Top Rated':
      return marketplaceProductSortDefault;
    default:
      return filter;
  }
}

int _compareNewest(Product a, Product b) {
  final aMs = a.createdAt?.millisecondsSinceEpoch;
  final bMs = b.createdAt?.millisecondsSinceEpoch;
  if (aMs != null && bMs != null && aMs != bMs) {
    return bMs.compareTo(aMs);
  }
  if (aMs != null && bMs == null) return -1;
  if (aMs == null && bMs != null) return 1;
  return b.id.compareTo(a.id);
}

List<String> deriveSubcategoriesForCategory({
  required String? categoryTitle,
  List<CategoryModel> categories = const [],
  List<SubcategoryModel> catalogSubs = const [],
}) {
  if (categoryTitle == null ||
      categoryTitle.trim().isEmpty ||
      normalizeCatalogKey(categoryTitle) == 'all') {
    return const <String>[];
  }

  return marketplaceSubcategoryTitles(
    catalogSubs: catalogSubs,
    categories: categories,
    selectedCategoryTitle: categoryTitle,
  );
}

List<Product> applyProductListFilter(List<Product> products, String filter) {
  final sort = normalizeProductSortFilter(filter);
  switch (sort) {
    case 'Lowest Price':
      return [...products]..sort((a, b) => a.price.compareTo(b.price));
    case 'Highest Price':
      return [...products]..sort((a, b) => b.price.compareTo(a.price));
    case 'Newest':
      return [...products]..sort(_compareNewest);
    case 'A-Z':
      return [...products]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    default:
      return [...products]..sort(_compareNewest);
  }
}

List<Product> filterProductsByMarketplacePrice(
  List<Product> products,
  ProductPriceRangeSelection selection,
) {
  if (!selection.isActive) return products;
  return products.where((p) => selection.includes(p.price)).toList();
}
