import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import '../../data/models/search_models.dart';

class SearchFilterBottomSheet extends StatefulWidget {
  final SearchFilterState currentFilters;
  final SearchFilterOptions filterOptions;
  final Function(SearchFilterState) onApply;

  const SearchFilterBottomSheet({
    super.key,
    required this.currentFilters,
    required this.filterOptions,
    required this.onApply,
  });

  static Future<void> show(
    BuildContext context, {
    required SearchFilterState currentFilters,
    required SearchFilterOptions filterOptions,
    required Function(SearchFilterState) onApply,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SearchFilterBottomSheet(
        currentFilters: currentFilters,
        filterOptions: filterOptions,
        onApply: onApply,
      ),
    );
  }

  @override
  State<SearchFilterBottomSheet> createState() => _SearchFilterBottomSheetState();
}

class _SearchFilterBottomSheetState extends State<SearchFilterBottomSheet> {
  late String? _selectedCategory;
  late String? _selectedBrand;
  late String? _selectedCondition;
  late String? _selectedLocation;
  late bool _inStockOnly;
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;

  static const List<String> defaultCategories = [
    'All',
    'Vehicles',
    'Property',
    'Phones & Tablets',
    'Electronics',
    'Home, Furniture & Appliances',
    'Fruits',
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.currentFilters.category ?? 'All';
    _selectedBrand = widget.currentFilters.brand;
    _selectedCondition = widget.currentFilters.condition;
    _selectedLocation = widget.currentFilters.location;
    _inStockOnly = widget.currentFilters.inStock == true;

    _minPriceController = TextEditingController(
      text: widget.currentFilters.minPrice != null && widget.currentFilters.minPrice! > 0
          ? widget.currentFilters.minPrice!.toStringAsFixed(0)
          : '',
    );
    _maxPriceController = TextEditingController(
      text: widget.currentFilters.maxPrice != null && widget.currentFilters.maxPrice! > 0
          ? widget.currentFilters.maxPrice!.toStringAsFixed(0)
          : '',
    );
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'All';
      _selectedBrand = null;
      _selectedCondition = null;
      _selectedLocation = null;
      _inStockOnly = false;
      _minPriceController.clear();
      _maxPriceController.clear();
    });
  }

  void _apply() {
    final min = double.tryParse(_minPriceController.text.trim());
    final max = double.tryParse(_maxPriceController.text.trim());

    final updated = widget.currentFilters.copyWith(
      category: (_selectedCategory == null || _selectedCategory == 'All') ? null : _selectedCategory,
      clearCategory: _selectedCategory == null || _selectedCategory == 'All',
      brand: _selectedBrand,
      clearBrand: _selectedBrand == null || _selectedBrand!.isEmpty,
      condition: _selectedCondition,
      clearCondition: _selectedCondition == null || _selectedCondition!.isEmpty,
      location: _selectedLocation,
      clearLocation: _selectedLocation == null || _selectedLocation!.isEmpty,
      inStock: _inStockOnly ? true : null,
      clearInStock: !_inStockOnly,
      minPrice: min,
      clearMinPrice: min == null || min <= 0,
      maxPrice: max,
      clearMaxPrice: max == null || max <= 0,
    );

    widget.onApply(updated);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final availableCategories = widget.filterOptions.categories.isNotEmpty
        ? ['All', ...widget.filterOptions.categories]
        : defaultCategories;

    final availableBrands = widget.filterOptions.brands;
    final availableConditions = widget.filterOptions.conditions;
    final availableLocations = widget.filterOptions.locations;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle & Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFF0F2F0))),
            ),
            child: Column(
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n?.filterProducts ?? 'Filter Products',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    TextButton(
                      onPressed: _resetFilters,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: const Color(0xFF176B3A),
                      ),
                      child: Text(
                        l10n?.resetAll ?? 'Reset All',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Filter content (scrollable)
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              children: [
                // 1. Categories
                _buildSectionTitle(l10n?.categoryLabel ?? 'Category'),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: availableCategories.map((cat) {
                    final isSelected = (_selectedCategory ?? 'All').toLowerCase() == cat.toLowerCase();
                    return ChoiceChip(
                      label: Text(cat == 'All' ? (l10n?.all ?? 'All') : context.trCategory(cat)),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategory = selected ? cat : 'All';
                        });
                      },
                      selectedColor: const Color(0xFFE8F5E9),
                      backgroundColor: const Color(0xFFF9FAFB),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFE5E7EB),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      labelStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? const Color(0xFF176B3A) : const Color(0xFF374151),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // 2. Price Range
                _buildSectionTitle(l10n?.priceRangeEtb ?? 'Price Range (ETB)'),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildPriceInput(
                        controller: _minPriceController,
                        hint: l10n?.minPrice ?? 'Min Price',
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '—',
                        style: TextStyle(color: Color(0xFF9CA3AF), fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      child: _buildPriceInput(
                        controller: _maxPriceController,
                        hint: l10n?.maxPrice ?? 'Max Price',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Quick price chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildQuickPriceChip(l10n?.under5k ?? 'Under 5K', null, 5000),
                    _buildQuickPriceChip(l10n?.range5kTo50k ?? '5K - 50K', 5000, 50000),
                    _buildQuickPriceChip(l10n?.range50kTo500k ?? '50K - 500K', 50000, 500000),
                    _buildQuickPriceChip(l10n?.above500k ?? '500K+', 500000, null),
                  ],
                ),

                const SizedBox(height: 24),

                // 3. Brand
                if (availableBrands.isNotEmpty) ...[
                  _buildSectionTitle(l10n?.specBrand ?? 'Brand'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableBrands.map((brand) {
                      final isSelected = _selectedBrand?.toLowerCase() == brand.toLowerCase();
                      return FilterChip(
                        label: Text(brand),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedBrand = selected ? brand : null;
                          });
                        },
                        selectedColor: const Color(0xFFE8F5E9),
                        backgroundColor: const Color(0xFFF9FAFB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFE5E7EB),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF176B3A) : const Color(0xFF374151),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // 4. Condition
                if (availableConditions.isNotEmpty) ...[
                  _buildSectionTitle(l10n?.specCondition ?? 'Condition'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableConditions.map((cond) {
                      final isSelected = _selectedCondition?.toLowerCase() == cond.toLowerCase();
                      return FilterChip(
                        label: Text(context.trCategory(cond)),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCondition = selected ? cond : null;
                          });
                        },
                        selectedColor: const Color(0xFFE8F5E9),
                        backgroundColor: const Color(0xFFF9FAFB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFE5E7EB),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF176B3A) : const Color(0xFF374151),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // 5. Location
                if (availableLocations.isNotEmpty) ...[
                  _buildSectionTitle(l10n?.specLocation ?? 'Location'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: availableLocations.map((loc) {
                      final isSelected = _selectedLocation?.toLowerCase() == loc.toLowerCase();
                      return FilterChip(
                        label: Text(loc),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedLocation = selected ? loc : null;
                          });
                        },
                        selectedColor: const Color(0xFFE8F5E9),
                        backgroundColor: const Color(0xFFF9FAFB),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: isSelected ? const Color(0xFF176B3A) : const Color(0xFFE5E7EB),
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        labelStyle: GoogleFonts.plusJakartaSans(
                          fontSize: 12.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? const Color(0xFF176B3A) : const Color(0xFF374151),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                ],

                // 6. In Stock Only
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n?.inStockOnly ?? 'In Stock Only',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF111827),
                              ),
                            ),
                            Text(
                              l10n?.inStockOnlyDesc ??
                                  'Show only products ready for immediate dispatch',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _inStockOnly,
                        activeTrackColor: const Color(0xFF176B3A),
                        onChanged: (val) {
                          setState(() => _inStockOnly = val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),

          // Bottom Action
          Container(
            padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF0F2F0))),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _apply,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176B3A),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  l10n?.applyFilters ?? 'Apply Filters',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF1F2937),
      ),
    );
  }

  Widget _buildPriceInput({
    required TextEditingController controller,
    required String hint,
  }) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF111827),
        ),
        decoration: InputDecoration(
          isDense: true,
          hintText: hint,
          hintStyle: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            color: const Color(0xFF9CA3AF),
          ),
          prefixText: 'ETB ',
          prefixStyle: GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildQuickPriceChip(String label, double? min, double? max) {
    return ActionChip(
      label: Text(label),
      onPressed: () {
        setState(() {
          _minPriceController.text = min != null ? min.toStringAsFixed(0) : '';
          _maxPriceController.text = max != null ? max.toStringAsFixed(0) : '';
        });
      },
      backgroundColor: const Color(0xFFF3F4F6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      labelStyle: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF374151),
      ),
    );
  }
}
