import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/widgets/marketplace_top_bar.dart';

/// Legacy [PreferredSizeWidget] wrapper — home uses [MarketplaceTopBar] in a fixed column.
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key, this.onDrawerOpen, this.onSearchChanged});

  final VoidCallback? onDrawerOpen;
  final Function(String)? onSearchChanged;

  @override
  Widget build(BuildContext context) {
    return const MarketplaceTopBar();
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(MarketplaceTopBar.barHeight);
}
