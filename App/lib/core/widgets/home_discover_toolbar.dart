import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_header_search.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_price_filter.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

/// Scrolls away with content (below logo bar).
class HomeDiscoverHeadline extends StatelessWidget {
  const HomeDiscoverHeadline({super.key});

  static const double blockHeight = 44;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.logoHeaderBackground,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Text(
        AppLocalizations.of(context)?.whatAreYouLookingFor ??
            'What are you looking for?',
        textAlign: TextAlign.center,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF111827),
          height: 1.2,
        ),
      ),
    );
  }
}

/// Pinned under status bar when user scrolls past logo + headline.
class HomeStickySearchFilterBar extends ConsumerWidget {
  const HomeStickySearchFilterBar({super.key});

  static const double preferredHeight = 64;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AppColors.logoHeaderBackground,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.logoHeaderBackground,
          border: Border(
            bottom: BorderSide(
              color: AppColors.logoHeaderBorder,
              width: 1,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const MarketplacePriceFilterChip(),
              const SizedBox(width: 10),
              const Expanded(child: MarketplaceSearchField()),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeStickySearchFilterDelegate extends SliverPersistentHeaderDelegate {
  HomeStickySearchFilterDelegate({required this.extent});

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
    return Material(
      color: AppColors.logoHeaderBackground,
      elevation: overlapsContent ? 2 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      child: SizedBox(
        height: extent,
        child: const HomeStickySearchFilterBar(),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant HomeStickySearchFilterDelegate oldDelegate) {
    return oldDelegate.extent != extent;
  }
}

/// Full block (headline + search) — use sliver layout on Home instead.
class HomeDiscoverToolbar extends ConsumerWidget {
  const HomeDiscoverToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HomeDiscoverHeadline(),
        HomeStickySearchFilterBar(),
      ],
    );
  }
}
