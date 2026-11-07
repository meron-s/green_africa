import 'package:flutter/material.dart';

/// Grid sizing tuned for ~6.4" phones (e.g. Samsung A32: 720×1600 logical).
/// Two product rows should fill the visible list area between chrome and bottom nav.
class ProductGridMetrics {
  ProductGridMetrics._();

  static const int crossAxisCount = 2;
  static const double crossAxisSpacing = 12;
  static const double mainAxisSpacing = 12;
  static const double horizontalPadding = 12;

  /// Taller grid cells → ~15% more height for the product image area (e.g. 100 → 115).
  static const double productImageHeightScale = 1.15;

  /// For `const` grid delegates (e.g. 0.72 → ~0.626 with +15% image height).
  static const double childAspectRatio072Tall =
      0.72 / productImageHeightScale;

  static double aspectRatioForTallerImages(double widthOverHeight) {
    return widthOverHeight / productImageHeightScale;
  }

  /// [reservedTop] / [reservedBottom]: app bars, category rails, search, bottom nav (px).
  static double childAspectRatio(
    BuildContext context, {
    double reservedTop = 300,
    double reservedBottom = 88,
  }) {
    final media = MediaQuery.of(context);
    final gridHeight = media.size.height -
        reservedTop -
        reservedBottom -
        media.padding.top -
        media.padding.bottom;
    final cardWidth =
        (media.size.width - horizontalPadding * 2 - crossAxisSpacing) / crossAxisCount;
    final cardHeight = (gridHeight - mainAxisSpacing) / 2;
    if (cardHeight <= 80 || cardWidth <= 0) {
      return aspectRatioForTallerImages(0.52);
    }
    return aspectRatioForTallerImages(
      (cardWidth / cardHeight).clamp(0.44, 0.56),
    );
  }

  static SliverGridDelegateWithFixedCrossAxisCount delegate(
    BuildContext context, {
    double reservedTop = 300,
    double reservedBottom = 88,
  }) {
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: crossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing,
      childAspectRatio: childAspectRatio(
        context,
        reservedTop: reservedTop,
        reservedBottom: reservedBottom,
      ),
    );
  }
}

/// Marketplace listing card colors (Forest Green price, pure white card, subtle green border).
class MarketplaceProductUi {
  MarketplaceProductUi._();

  static const Color priceGreen = Color(0xFF176B3A); // Forest Green #176B3A
  static const Color accentOrange = Color(0xFFEA580C);
  static const Color titleColor = Color(0xFF111827);
  static const Color metaColor = Color(0xFF6B7280);
  static const Color cardBackground = Colors.white; // Pure White #FFFFFF
  static const Color cardBorder = Color(0xFFE2EBE3); // Subtle Green #E2EBE3
  static const double cardRadius = 16;
  static const double imageRadius = 16;

  static BoxDecoration cardDecoration = BoxDecoration(
    color: cardBackground,
    borderRadius: BorderRadius.circular(cardRadius),
    border: Border.all(color: cardBorder, width: 1),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.04),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );

  /// Slightly off-white so the tag reads on the white card without a heavy chip look.
  static const Color categoryTagFill = Color(0xFFF7F8FA);
  static const Color categoryTagBorder = Color(0xFFE9ECF0);
  static const Color categoryTagText = Color(0xFF6B7280);

  static BoxDecoration get categoryTagDecoration => BoxDecoration(
        color: categoryTagFill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: categoryTagBorder, width: 0.6),
      );
}
