import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';

/// App logo asset used in customer and merchant headers.
class AppBrandLogo {
  AppBrandLogo._();

  static const String assetPath = 'assets/images/icon.png';

  static Widget image({BoxFit fit = BoxFit.contain}) {
    return Image.asset(
      assetPath,
      fit: fit,
      errorBuilder: (_, __, ___) => const Icon(
        Icons.eco_rounded,
        color: AppColors.primaryGreen,
      ),
    );
  }
}

/// Logo on merchant overview header — no frame, fills the slot.
class AppBrandLogoBox extends StatelessWidget {
  const AppBrandLogoBox({
    super.key,
    this.size = 48,
    this.borderRadius = 12,
    // Legacy — kept for hot reload after removing green frame fields.
    this.padding = 0,
    this.backgroundColor = Colors.transparent,
  });

  final double size;
  final double borderRadius;
  final double padding;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(
        width: size,
        height: size,
        child: Padding(
          padding: EdgeInsets.all(padding),
          child: AppBrandLogo.image(fit: BoxFit.cover),
        ),
      ),
    );
  }
}

/// Logo on Farm Hub hero — circle clip, no border ring.
class AppBrandLogoCircle extends StatelessWidget {
  const AppBrandLogoCircle({
    super.key,
    this.diameter = 88,
    // Legacy — kept for hot reload after removing white ring fields.
    this.logoPadding = 0,
    this.backgroundColor = Colors.transparent,
    this.borderColor = Colors.transparent,
    this.borderWidth = 0,
  });

  final double diameter;
  final double logoPadding;
  final Color backgroundColor;
  final Color borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: Padding(
          padding: EdgeInsets.all(logoPadding),
          child: AppBrandLogo.image(fit: BoxFit.cover),
        ),
      ),
    );
  }
}
