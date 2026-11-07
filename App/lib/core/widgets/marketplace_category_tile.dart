import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';

/// Shared category chip UI for Home and Categories tabs.
class MarketplaceCategoryTile extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;
  final String? imageUrl;
  final IconData? icon;
  final bool showIconWhenNoImage;

  const MarketplaceCategoryTile({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
    this.imageUrl,
    this.icon,
    this.showIconWhenNoImage = false,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = ImageHelper.extractImageUrl(imageUrl);
    final hasImage = resolvedUrl != null && resolvedUrl.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primaryGreen
                    : const Color(0xFFEFF7F2),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryGreenDark
                      : Colors.transparent,
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primaryGreen.withValues(alpha: 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: showIconWhenNoImage && !hasImage && icon != null
                    ? Icon(
                        icon,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF1B6B48),
                        size: 22,
                      )
                    : hasImage
                        ? ImageHelper.buildNetworkImage(
                            url: resolvedUrl,
                            fit: BoxFit.cover,
                            width: 48,
                            height: 48,
                            placeholder: const SizedBox.expand(),
                            errorWidget: icon != null
                                ? Icon(
                                    icon,
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF1B6B48),
                                    size: 22,
                                  )
                                : const SizedBox.expand(),
                          )
                        : (icon != null
                            ? Icon(
                                icon,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1B6B48),
                                size: 22,
                              )
                            : const SizedBox.expand()),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? AppColors.primaryGreen
                    : const Color(0xFF1F2937),
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
