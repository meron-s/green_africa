import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_card.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import '../widgets/product_skeleton.dart';

class NewArrivalsPage extends ConsumerWidget {
  const NewArrivalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final productsAsync = ref.watch(productsProvider);
    final newArrivals = ref.watch(newArrivalsProductsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAF7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: Colors.green.shade700),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n?.newArrivals ?? 'New Arrivals',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.green.shade900,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(productsProvider.notifier).refresh();
        },
        color: Colors.green.shade700,
        child: productsAsync.when(
          loading: () => const SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.only(top: 16),
              child: HomeProductsFeedSkeleton(count: 6),
            ),
          ),
          error: (error, stackTrace) => Center(
            child: Text(
              l10n?.errorLoadingNewArrivals ?? 'Error loading new arrivals',
              style: GoogleFonts.plusJakartaSans(color: Colors.grey),
            ),
          ),
          data: (_) {
            if (newArrivals.isEmpty) {
              return Center(
                child: Text(
                  l10n?.noNewArrivalsAvailable ?? 'No new arrivals available',
                  style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                ),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: ProductGridMetrics.delegate(
                context,
                reservedTop: 100,
                reservedBottom: 24,
              ),
              itemCount: newArrivals.length,
              itemBuilder: (context, index) {
                final product = newArrivals[index];
                return ProductCard(
                  product: product,
                  heroTag: 'new_${product.id}',
                );
              },
            );
          },
        ),
      ),
    );
  }
}
