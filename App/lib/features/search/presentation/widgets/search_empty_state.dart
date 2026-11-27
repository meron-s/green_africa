import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class SearchEmptyState extends StatelessWidget {
  final String query;
  final bool hasActiveFilters;
  final VoidCallback onClearFilters;
  final VoidCallback onClearSearch;

  const SearchEmptyState({
    super.key,
    required this.query,
    required this.hasActiveFilters,
    required this.onClearFilters,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F7F1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 42,
                color: Color(0xFF176B3A),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n?.noProductsFoundTitle ?? 'No Products Found',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            if (query.isNotEmpty)
              Text(
                l10n?.noMatchForQuery(query) ?? 'We couldn\'t find any match for "$query"',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF6B7280),
                ),
              )
            else
              Text(
                l10n?.noProductsMatchFilters ?? 'No products match your selected filters',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  color: const Color(0xFF6B7280),
                ),
              ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.suggestionsLabel ?? 'Suggestions:',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildTip(l10n?.tipCheckSpelling ?? 'Check the spelling of your keywords'),
                  _buildTip(l10n?.tipGeneralKeywords ?? 'Try more general keywords (e.g. "Toyota", "Samsung", "Mango")'),
                  _buildTip(l10n?.tipSearchSpecs ?? 'Search by category, model or specification'),
                  if (hasActiveFilters)
                    _buildTip(l10n?.tipRemoveFilters ?? 'Remove some filters to expand your search'),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (hasActiveFilters)
                  ElevatedButton.icon(
                    onPressed: onClearFilters,
                    icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                    label: Text(l10n?.clearFilters ?? 'Clear Filters'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF176B3A),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                if (hasActiveFilters && query.isNotEmpty) const SizedBox(width: 12),
                if (query.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: onClearSearch,
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: Text(l10n?.resetSearch ?? 'Reset Search'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF374151),
                      side: const BorderSide(color: Color(0xFFD1D5DB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      textStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: Color(0xFF176B3A), fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                color: const Color(0xFF4B5563),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
