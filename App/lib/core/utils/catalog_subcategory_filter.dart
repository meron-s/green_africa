import 'package:ecommerce_app_1/core/utils/catalog_subcategory_keys.dart';
import 'package:ecommerce_app_1/features/catagories/data/models/category_model.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';

export 'catalog_subcategory_keys.dart';

CategoryModel? resolveParentCategory(
  SubcategoryModel sub,
  List<CategoryModel> categories,
) {
  final raw = sub.parentCategoryRaw;
  if (raw == null || raw.isEmpty) return null;

  final key = normalizeCatalogKey(raw);
  for (final cat in categories) {
    if (normalizeCatalogKey(cat.id) == key ||
        normalizeCatalogKey(cat.title) == key) {
      return cat;
    }
  }
  return null;
}

/// Same rule as admin Add Product: `sub.category === selectedCategoryTitle`.
bool subcategoryBelongsToCategoryTitle(
  SubcategoryModel sub,
  String? selectedCategoryTitle,
) {
  if (selectedCategoryTitle == null || selectedCategoryTitle.trim().isEmpty) {
    return false;
  }
  final parent = normalizeCatalogKey(
    sub.parentCategoryRaw ?? sub.category,
  );
  if (parent.isEmpty) return false;
  return parent == normalizeCatalogKey(selectedCategoryTitle);
}

bool subcategoryBelongsToCategory(
  SubcategoryModel sub,
  CategoryModel? selectedCategory,
  List<CategoryModel> categories,
) {
  if (selectedCategory == null) return false;

  if (subcategoryBelongsToCategoryTitle(sub, selectedCategory.title)) {
    return true;
  }

  final parent = resolveParentCategory(sub, categories);
  if (parent != null) {
    return parent.id == selectedCategory.id ||
        normalizeCatalogKey(parent.title) ==
            normalizeCatalogKey(selectedCategory.title);
  }

  final raw = sub.parentCategoryRaw;
  if (raw == null || raw.isEmpty) return false;

  final rawKey = normalizeCatalogKey(raw);
  return rawKey == normalizeCatalogKey(selectedCategory.id) ||
      rawKey == normalizeCatalogKey(selectedCategory.title);
}

List<String> subcategoryTitlesForCategory({
  required List<SubcategoryModel> allSubs,
  CategoryModel? selectedCategory,
  List<CategoryModel> categories = const [],
  String? selectedCategoryTitle,
  String otherLabel = 'Other',
  String? preserveSelection,
}) {
  final title = selectedCategoryTitle ?? selectedCategory?.title;
  if (title == null || title.trim().isEmpty) {
    return [otherLabel];
  }

  final names = allSubs
      .where(
        (sub) =>
            subcategoryBelongsToCategoryTitle(sub, title) ||
            (selectedCategory != null &&
                subcategoryBelongsToCategory(sub, selectedCategory, categories)),
      )
      .map((sub) => sub.title.trim())
      .where((title) => title.isNotEmpty)
      .toSet()
      .toList();

  names.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  final hasOther = names.any(
    (name) => normalizeCatalogKey(name) == normalizeCatalogKey(otherLabel),
  );
  if (!hasOther) {
    names.add(otherLabel);
  }

  if (preserveSelection != null &&
      preserveSelection.trim().isNotEmpty &&
      !names.any(
        (n) =>
            normalizeCatalogKey(n) == normalizeCatalogKey(preserveSelection),
      )) {
    names.insert(0, preserveSelection.trim());
  }

  return names.isEmpty ? [otherLabel] : names;
}

CategoryModel? categoryByTitleOrId(
  String? titleOrId,
  List<CategoryModel> categories,
) {
  if (titleOrId == null || titleOrId.trim().isEmpty) return null;
  final key = normalizeCatalogKey(titleOrId);
  for (final cat in categories) {
    if (normalizeCatalogKey(cat.title) == key ||
        normalizeCatalogKey(cat.id) == key) {
      return cat;
    }
  }
  return null;
}

bool productBelongsToCategory(
  Product product,
  CategoryModel category,
  List<CategoryModel> categories,
) {
  final prodKey = normalizeCatalogKey(product.category);
  if (prodKey.isEmpty) return false;

  if (prodKey == normalizeCatalogKey(category.title) ||
      prodKey == normalizeCatalogKey(category.id)) {
    return true;
  }

  for (final c in categories) {
    if (prodKey != normalizeCatalogKey(c.title) &&
        prodKey != normalizeCatalogKey(c.id)) {
      continue;
    }
    return c.id == category.id ||
        normalizeCatalogKey(c.title) == normalizeCatalogKey(category.title);
  }
  return false;
}

List<String> _mergeSubcategoryTitleLists(
  List<String> primary,
  List<String> secondary,
) {
  final seen = <String>{};
  final merged = <String>[];
  for (final list in [primary, secondary]) {
    for (final label in list) {
      final trimmed = label.trim();
      if (trimmed.isEmpty) continue;
      if (seen.add(normalizeCatalogKey(trimmed))) {
        merged.add(trimmed);
      }
    }
  }
  return merged;
}

/// Admin catalog subs for the selected category (Home / Categories tab).
List<String> marketplaceSubcategoryTitles({
  required List<SubcategoryModel> catalogSubs,
  required List<CategoryModel> categories,
  CategoryModel? selectedCategory,
  String? selectedCategoryTitle,
  String otherLabel = 'Other',
}) {
  final title = selectedCategoryTitle ?? selectedCategory?.title;
  if (title == null || title.trim().isEmpty) {
    return const <String>[];
  }
  if (normalizeCatalogKey(title) == 'all') {
    return const <String>[];
  }

  final category =
      selectedCategory ?? categoryByTitleOrId(title, categories);
  if (category == null) {
    return const <String>[];
  }

  final fromCatalog = subcategoryTitlesForCategory(
    allSubs: catalogSubs,
    selectedCategory: category,
    categories: categories,
    selectedCategoryTitle: category.title,
    otherLabel: otherLabel,
  );

  final embeddedTitles = category.subcategories
      .map((s) => s.title.trim())
      .where((t) => t.isNotEmpty)
      .toList();

  return _mergeSubcategoryTitleLists(fromCatalog, embeddedTitles);
}
