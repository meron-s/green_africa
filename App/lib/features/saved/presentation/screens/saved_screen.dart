import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import '../providers/wishlist_provider.dart';
import '../widgets/saved_product_card.dart';
import '../widgets/empty_wishlist_view.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(savedProductsProvider);

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: null,
        title: Text(AppLocalizations.of(context)!.savedHarvest, style: GoogleFonts.plusJakartaSans(color: AppColors.slate900, fontWeight: FontWeight.w800, fontSize: 20)),
        actions: [
          wishlist.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.delete_sweep_rounded, color: Colors.red.shade400),
                  onPressed: () => _showClearDialog(context, ref),
                )
              : const SizedBox.shrink(),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Properly refresh wishlist data by reading the notifier
          await ref.read(savedProductsProvider.notifier).refresh();
        },
        color: AppColors.primaryGreen,
        backgroundColor: Colors.white,
        child: wishlist.isEmpty
            ? const EmptyWishlistView()
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: ProductGridMetrics.childAspectRatio072Tall,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemCount: wishlist.length,
                itemBuilder: (context, index) {
                  final product = wishlist[index];
                  return SavedProductCard(
                    item: product,
                    onRemove: () {},
                  );
                },
              ),
      ),
    );
  }

  void _showClearDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          l10n.clearList,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, color: Colors.black),
        ),
        content: Text(
          l10n.clearListConfirm,
          style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade700),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancel,
              style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade600, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () async {
              ref.read(savedProductsProvider.notifier).clearWishlist();
              Navigator.pop(context);
            },
            child: Text(
              l10n.clearAll,
              style: GoogleFonts.plusJakartaSans(color: Colors.red, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
