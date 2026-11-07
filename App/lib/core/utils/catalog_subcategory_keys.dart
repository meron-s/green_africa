String normalizeCatalogKey(String? value) {
  if (value == null) return '';
  return value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

/// Parent category label or id as stored on the subcategory row (API / admin).
String? extractSubcategoryParentRaw(dynamic raw) {
  if (raw == null) return null;
  if (raw is Map) {
    final title = raw['title']?.toString().trim();
    if (title != null && title.isNotEmpty) return title;
    final id = raw['_id']?.toString() ?? raw['id']?.toString();
    if (id != null && id.trim().isNotEmpty) return id.trim();
    return null;
  }
  final text = raw.toString().trim();
  return text.isEmpty ? null : text;
}
