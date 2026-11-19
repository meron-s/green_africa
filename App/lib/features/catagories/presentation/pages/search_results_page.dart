import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/features/search/presentation/screens/search_screen.dart';

class SearchResultsPage extends StatelessWidget {
  final String initialQuery;
  final String? initialCategory;

  const SearchResultsPage({
    super.key,
    this.initialQuery = '',
    this.initialCategory,
  });

  @override
  Widget build(BuildContext context) {
    return SearchScreen(
      initialQuery: initialQuery,
      initialCategory: initialCategory,
    );
  }
}
