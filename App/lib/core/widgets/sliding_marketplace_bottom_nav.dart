import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/bottom_nav_visibility_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/home_bottom_nav.dart';

/// Hides on scroll down, shows on scroll up (see [BottomNavVisibleNotifier]).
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
    final visible = ref.watch(bottomNavVisibleProvider);
    final height = totalHeight(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOutCubic,
      height: visible ? height : 0,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: Transform.translate(
          offset: Offset(0, visible ? 0 : 12),
          child: CustomBottomNavBar(
            currentIndex: currentIndex,
            onTap: onTap,
          ),
        ),
      ),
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
