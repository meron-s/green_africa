import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class MarketplaceSubcategoryRail extends StatelessWidget {
  const MarketplaceSubcategoryRail({
    super.key,
    required this.subcategories,
    required this.selectedSubcategory,
    required this.onSelect,
    this.horizontalPadding = 16,
  });

  final List<String> subcategories;
  final String? selectedSubcategory;
  final ValueChanged<String> onSelect;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    if (subcategories.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
        physics: const BouncingScrollPhysics(),
        itemCount: subcategories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected =
                selectedSubcategory == null ||
                selectedSubcategory!.trim().isEmpty;
            return _SubcategoryChip(
              label: context.trCategory('All'),
              isSelected: isSelected,
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect('');
              },
            );
          }

          final sub = subcategories[index - 1];
          final isSelected =
              selectedSubcategory?.toLowerCase() == sub.toLowerCase();
          return _SubcategoryChip(
            label: context.trCategory(sub),
            isSelected: isSelected,
            onTap: () {
              HapticFeedback.selectionClick();
              onSelect(sub);
            },
          );
        },
      ),
    );
  }
}

/// Label + soft panel for subcategory chips (Home / Categories).
class MarketplaceSubcategorySection extends StatelessWidget {
  const MarketplaceSubcategorySection({
    super.key,
    required this.subcategories,
    required this.selectedSubcategory,
    required this.onSelect,
    this.title = 'Subcategories',
  });

  final List<String> subcategories;
  final String? selectedSubcategory;
  final ValueChanged<String> onSelect;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (subcategories.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          Divider(
            height: 1,
            thickness: 1,
            color: AppColors.borderSoft.withValues(alpha: 0.9),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text(
              title == 'Subcategories'
                  ? (AppLocalizations.of(context)?.subcategories ?? title)
                  : title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: MarketplaceSubcategoryRail(
              subcategories: subcategories,
              selectedSubcategory: selectedSubcategory,
              onSelect: onSelect,
              horizontalPadding: 0,
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _SubcategoryChip extends StatelessWidget {
  const _SubcategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryGreen
                  : AppColors.borderLight,
            ),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.textBody,
            ),
          ),
        ),
      ),
    );
  }
}
