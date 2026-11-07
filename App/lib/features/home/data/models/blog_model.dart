class BlogModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String subcategory;
  final String author;
  final List<String> images;
  final DateTime createdAt;

  BlogModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.subcategory,
    required this.author,
    required this.images,
    required this.createdAt,
  });

  factory BlogModel.fromJson(Map<String, dynamic> json) {
    final rawImages = json['images'] as List<dynamic>? ?? [];
    final imageUrls = rawImages
        .map((img) {
          if (img is Map) return img['secure_url']?.toString() ?? '';
          return img.toString();
        })
        .where((url) => url.isNotEmpty)
        .toList();

    return BlogModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      subcategory: json['subcategory']?.toString() ?? '',
      author: json['author']?.toString() ?? 'Admin',
      images: imageUrls,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'title': title,
      'description': description,
      'category': category,
      'subcategory': subcategory,
      'author': author,
      'images': images,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get firstImage => images.isNotEmpty ? images.first : '';
}
