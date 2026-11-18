import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/widgets/app_brand_logo.dart';
import 'package:ecommerce_app_1/core/widgets/language_toggle_button.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_profile_menu_button.dart';

/// Fixed marketplace header: logo (left) · language · profile (right).
class MarketplaceTopBar extends StatelessWidget {
  const MarketplaceTopBar({super.key});

  static const double barHeight = 56;

  static Color get headerColor => AppColors.logoHeaderBackground;

  static double totalHeight(BuildContext context) =>
      barHeight + MediaQuery.paddingOf(context).top;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: headerColor,
      elevation: 0,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.logoHeaderBackground,
          border: Border(
            bottom: BorderSide(
              color: AppColors.logoHeaderBorder,
            ),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: barHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 10, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _HeaderLogo(),
                    ),
                  ),
                  const LanguageToggleButton(compact: true),
                  const SizedBox(width: 8),
                  const MarketplaceProfileMenuButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.logoHeaderBackground,
      child: SizedBox(
        height: 40,
        width: 40,
        child: AppBrandLogo.image(fit: BoxFit.contain),
      ),
    );
  }
}

/// Pinned header for [CustomScrollView] (Categories tab).
class MarketplaceHeaderDelegate extends SliverPersistentHeaderDelegate {
  MarketplaceHeaderDelegate(this.extent);

  final double extent;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return const MarketplaceTopBar();
  }

  @override
  bool shouldRebuild(covariant MarketplaceHeaderDelegate oldDelegate) {
    return oldDelegate.extent != extent;
  }
}
