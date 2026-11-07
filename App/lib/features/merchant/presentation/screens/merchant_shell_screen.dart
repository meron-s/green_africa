import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/new_chat_list_screen.dart';
import '../providers/merchant_providers.dart';
import 'merchant_dashboard_screen.dart';
import 'merchant_products_screen.dart';
import 'merchant_profile_screen.dart';

class _NavItem {
  final IconData outlineIcon;
  final IconData activeIcon;
  final String label;

  const _NavItem({
    required this.outlineIcon,
    required this.activeIcon,
    required this.label,
  });
}

class MerchantShellScreen extends ConsumerWidget {
  const MerchantShellScreen({super.key});

  static const List<_NavItem> _navItems = [
    _NavItem(
      outlineIcon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      label: 'Overview',
    ),
    _NavItem(
      outlineIcon: Icons.inventory_2_outlined,
      activeIcon: Icons.inventory_2_rounded,
      label: 'Catalog',
    ),
    _NavItem(
      outlineIcon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
      label: 'Messages',
    ),
    _NavItem(
      outlineIcon: Icons.storefront_outlined,
      activeIcon: Icons.storefront_rounded,
      label: 'Farm Hub',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(merchantNavIndexProvider);
    final unreadCount = ref.watch(unreadCountProvider).value ?? 0;

    const List<Widget> pages = [
      MerchantDashboardScreen(),
      MerchantProductsScreen(),
      NewChatListScreen(),
      MerchantProfileScreen(),
    ];

    final int safeIndex = currentIndex.clamp(0, pages.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: safeIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.15))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Container(
            height: 68,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final isSelected = safeIndex == index;

                return _AnimatedNavBarButton(
                  item: item,
                  isSelected: isSelected,
                  badge: index == 2 ? unreadCount : 0,
                  onTap: () {
                    ref.read(merchantNavIndexProvider.notifier).state = index;
                  },
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedNavBarButton extends StatelessWidget {
  final _NavItem item;
  final bool isSelected;
  final int badge;
  final VoidCallback onTap;

  const _AnimatedNavBarButton({
    required this.item,
    required this.isSelected,
    this.badge = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeColor = AppColors.primaryGreen;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.fastOutSlowIn,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 12,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: isSelected ? activeColor.withValues(alpha: 0.28) : Colors.transparent,
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.12 : 1.0,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.fastOutSlowIn,
                  child: Icon(
                    isSelected ? item.activeIcon : item.outlineIcon,
                    color: isSelected ? Colors.white : AppColors.textMuted,
                    size: 22,
                  ),
                ),
                if (badge > 0)
                  Positioned(
                    top: -6,
                    right: -8,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 17, minHeight: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentGreen,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(color: Colors.white, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.accentGreen.withValues(alpha: 0.4),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badge > 99 ? '99+' : badge.toString(),
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 10,
                          height: 1.1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  item.label,
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              secondChild: const SizedBox.shrink(),
              crossFadeState: isSelected ? CrossFadeState.showFirst : CrossFadeState.showSecond,
              duration: const Duration(milliseconds: 220),
            ),
          ],
        ),
      ),
    );
  }
}
