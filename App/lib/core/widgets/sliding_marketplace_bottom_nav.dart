import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/bottom_nav_visibility_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/home_bottom_nav.dart';

/// Permanent fixed bottom navigation bar: rock-solid at the bottom of the screen,
/// never floats, hides, or causes viewport shifting on phones.
class SlidingMarketplaceBottomNav extends ConsumerWidget {
  const SlidingMarketplaceBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static double totalHeight(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    return CustomBottomNavBar.barContentHeight + bottomPadding;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CustomBottomNavBar(
      currentIndex: currentIndex,
      onTap: onTap,
    );
  }
}

/// Scroll updates from any descendant list (Saved, Categories, Home, etc.).
class MarketplaceScrollBottomNavListener extends ConsumerWidget {
  const MarketplaceScrollBottomNavListener({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        ref
            .read(bottomNavVisibleProvider.notifier)
            .handleScrollNotification(notification);
        return false;
      },
      child: child,
    );
  }
}

/// Call from a [ScrollController] listener for primary feeds (Home / Categories).
void reportScrollPositionForBottomNav(
  WidgetRef ref,
  ScrollPosition position,
) {
  ref.read(bottomNavVisibleProvider.notifier).updateFromScrollPosition(position);
}
