import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class SearchHistoryChips extends StatelessWidget {
  final List<String> recentSearches;
  final List<String> popularSearches;
  final Function(String) onSelectSearch;
  final Function(String) onRemoveRecent;
  final VoidCallback onClearAllRecent;
  final Function(String) onSelectCategory;

  const SearchHistoryChips({
    super.key,
    required this.recentSearches,
    required this.popularSearches,
    required this.onSelectSearch,
    required this.onRemoveRecent,
    required this.onClearAllRecent,
    required this.onSelectCategory,
  });

  static const List<Map<String, dynamic>> categoryShortcuts = [
    {'name': 'Vehicles', 'icon': Icons.directions_car_rounded},
    {'name': 'Property', 'icon': Icons.home_work_rounded},
    {'name': 'Phones & Tablets', 'icon': Icons.phone_android_rounded},
    {'name': 'Electronics', 'icon': Icons.devices_other_rounded},
    {'name': 'Home, Furniture & Appliances', 'icon': Icons.chair_rounded},
    {'name': 'Fruits', 'icon': Icons.eco_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      children: [
        // 1. Recent Searches
        if (recentSearches.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.history_rounded, size: 18, color: Color(0xFF4B5563)),
                  const SizedBox(width: 8),
                  Text(
                    l10n?.recentSearches ?? 'Recent Searches',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: onClearAllRecent,
                child: Text(
                  l10n?.clearAll ?? 'Clear all',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFDC2626),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recentSearches.map((term) {
              return Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onSelectSearch(term),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            term,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF374151),
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => onRemoveRecent(term),
                            child: const Padding(
                              padding: EdgeInsets.all(2.0),
                              child: Icon(
                                Icons.close_rounded,
                                size: 14,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
        ],

        // 2. Popular Searches
        Row(
          children: [
            const Icon(Icons.trending_up_rounded, size: 18, color: Color(0xFF176B3A)),
            const SizedBox(width: 8),
            Text(
              l10n?.popularSearches ?? 'Popular Searches',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: popularSearches.map((term) {
            return ActionChip(
              avatar: const Icon(Icons.search_rounded, size: 14, color: Color(0xFF176B3A)),
              label: Text(term),
              onPressed: () => onSelectSearch(term),
              backgroundColor: const Color(0xFFF9FAFB),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              labelStyle: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF374151),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 28),

        // 3. Category Shortcuts
        Row(
          children: [
            const Icon(Icons.category_outlined, size: 18, color: Color(0xFF176B3A)),
            const SizedBox(width: 8),
            Text(
              l10n?.exploreByCategory ?? 'Explore by Category',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: categoryShortcuts.length,
          itemBuilder: (context, index) {
            final cat = categoryShortcuts[index];
            final name = cat['name'] as String;
            final icon = cat['icon'] as IconData;

            return InkWell(
              onTap: () => onSelectCategory(name),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, size: 18, color: const Color(0xFF176B3A)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.trCategory(name),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
