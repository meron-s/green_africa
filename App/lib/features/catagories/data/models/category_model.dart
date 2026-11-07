import 'package:ecommerce_app_1/core/utils/catalog_subcategory_keys.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';

class CategoryModel {
  final String id;
  final String title;
  final String? image;
  final List<SubcategoryModel> subcategories;

  CategoryModel({
    required this.id,
    required this.title,
    this.image,
    this.subcategories = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final subcategoriesList = (json['subcategories'] as List<dynamic>?)
            ?.map((sub) => SubcategoryModel.fromJson(sub as Map<String, dynamic>))
            .toList() ??
        [];

    return CategoryModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      image: ImageHelper.extractImageUrl(json['image']),
      subcategories: subcategoriesList,
    );
  }
}

class SubcategoryModel {
  final String id;
  final String title;
  final String? category;
  final String? parentCategoryRaw;

  SubcategoryModel({
    required this.id,
    required this.title,
    this.category,
    this.parentCategoryRaw,
  });

  factory SubcategoryModel.fromJson(Map<String, dynamic> json) {
    final parentRaw = extractSubcategoryParentRaw(
      json['category'] ??
          json['categoryTitle'] ??
          json['category_title'] ??
          json['parentCategory'] ??
          json['parent_category'],
    );

    return SubcategoryModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      category: parentRaw,
      parentCategoryRaw: parentRaw,
    );
  }
}
