import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';

/// App logo asset used in customer and merchant headers.
class AppBrandLogo {
  AppBrandLogo._();

  static const String assetPath = 'assets/images/icon.png';
  static const String fallbackAssetPath = 'assets/images/agri_shop_logo.png';

  static Widget image({
    double? width,
    double? height,
    BoxFit fit = BoxFit.contain,
  }) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => Image.asset(
        fallbackAssetPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => const Icon(
          Icons.eco_rounded,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }
}

/// Logo on merchant overview header — clean white badge for dark and light headers.
class AppBrandLogoBox extends StatelessWidget {
  const AppBrandLogoBox({
    super.key,
    this.size = 48,
    this.borderRadius = 12,
    this.padding = 4,
    this.backgroundColor = Colors.white,
  });

  final double size;
  final double borderRadius;
  final double padding;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: backgroundColor == Colors.transparent
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(padding),
      child: AppBrandLogo.image(fit: BoxFit.contain),
    );
  }
}

/// Logo on Farm Hub hero — circle clip with white backing for contrast on dark headers.
class AppBrandLogoCircle extends StatelessWidget {
  const AppBrandLogoCircle({
    super.key,
    this.diameter = 88,
    this.logoPadding = 8,
    this.backgroundColor = Colors.white,
    this.borderColor = Colors.white30,
    this.borderWidth = 2,
  });

  final double diameter;
  final double logoPadding;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor,
        border: borderWidth > 0
            ? Border.all(color: borderColor, width: borderWidth)
            : null,
        boxShadow: backgroundColor == Colors.transparent
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      padding: EdgeInsets.all(logoPadding),
      child: ClipOval(
        child: AppBrandLogo.image(fit: BoxFit.contain),
      ),
    );
  }
}
