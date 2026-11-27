import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';

/// Soft grey category label (no location icon) for marketplace product cards.
class MarketplaceProductCategoryTag extends StatelessWidget {
  final String category;

  /// Legacy; ignored — pill always hugs the label width (kept for hot reload).
  final bool expand;

  const MarketplaceProductCategoryTag({
    super.key,
    required this.category,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    assert(() {
      expand;
      return true;
    }());
    final rawLabel = category.trim().isEmpty ? 'General' : category.trim();
    final label = context.trCategory(rawLabel);
    final textStyle = GoogleFonts.plusJakartaSans(
      fontSize: 10,
      fontWeight: FontWeight.w600,
      color: MarketplaceProductUi.categoryTagText,
      height: 1.15,
    );

    return DecoratedBox(
      decoration: MarketplaceProductUi.categoryTagDecoration,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyle,
        ),
      ),
    );
  }
}

/// Shared card chrome for grid product tiles (image + footer).
class MarketplaceProductCardShell extends StatelessWidget {
  final Widget imageSection;
  final Widget footer;
  final VoidCallback? onTap;

  const MarketplaceProductCardShell({
    super.key,
    required this.imageSection,
    required this.footer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: DecoratedBox(
        decoration: MarketplaceProductUi.cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 22,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(MarketplaceProductUi.imageRadius),
                ),
                child: imageSection,
              ),
            ),
            footer,
          ],
        ),
      ),
    );
  }
}
