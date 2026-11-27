import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/data/models/product_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/product_detail.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'package:ecommerce_app_1/core/localization/category_localizer.dart';

class HarvestPicksDrawer extends ConsumerWidget {
  const HarvestPicksDrawer({super.key});

  static const Color _farmGreen = AppColors.emerald800;
  static const Color _vibrantGreen = AppColors.emerald700;
  static const Color _surfaceColor = AppColors.slate50;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(productsProvider);
    final surprisePicks = ref.watch(surprisePicksProductsProvider);

    return Drawer(
      width: MediaQuery.of(context).size.width * 0.88,
      backgroundColor: _surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(32)),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: productsAsync.isLoading
                ? Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primaryGreen),
                    ),
                  )
                : surprisePicks.isEmpty
                    ? Center(
                        child: Text(
                          AppLocalizations.of(context)?.noSurprisePicks ??
                              'No surprise picks available',
                          style: GoogleFonts.plusJakartaSans(color: Colors.grey),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await ref.read(productsProvider.notifier).refresh();
                        },
                        color: AppColors.primaryGreen,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                          physics: const BouncingScrollPhysics(),
                          children: [
                            _buildSectionLabel(AppLocalizations.of(context)?.surprisePicks ?? 'SURPRISE PICKS'),
                            ...surprisePicks.map((p) => _buildCard(context, p)),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
      decoration: BoxDecoration(
        color: _farmGreen,
        borderRadius: const BorderRadius.only(bottomRight: Radius.circular(40)),
        boxShadow: [
          BoxShadow(color: _farmGreen.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close_fullscreen_rounded, color: Colors.white, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 28),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: AppLocalizations.of(context)?.surprisePicksLine1 ?? 'Surprise\n',
                  style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, height: 1),
                ),
                TextSpan(
                  text: AppLocalizations.of(context)?.surprisePicksLine2 ?? 'Picks!',
                  style: GoogleFonts.plusJakartaSans(color: AppColors.accentLime, fontSize: 36, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            AppLocalizations.of(context)?.surprisePicksDrawerDesc ??
                'A curated set of products tagged as Surprise-pick.',
            style: GoogleFonts.plusJakartaSans(color: Colors.white.withOpacity(0.5), fontSize: 14, fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 16, top: 12),
      child: Text(
        label,
        style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.grey.shade400, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildCard(BuildContext context, Product product) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProductDetailScreen(product: product, heroTag: 'surprise_${product.id}')),
        );
      },
      child: Container(
        height: 130,
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 24, offset: const Offset(0, 12))],
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Stack(
                children: [
                  Container(
                    width: 100,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: Colors.grey.shade100,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: product.image.isNotEmpty
                          ? Image.network(
                              product.image,
                              fit: BoxFit.cover,
                              width: 100,
                              height: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  width: 100,
                                  height: double.infinity,
                                  color: Colors.grey.shade100,
                                  child: const Icon(Icons.eco_rounded, color: AppColors.emerald700),
                                );
                              },
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return Container(
                                  width: 100,
                                  height: double.infinity,
                                  color: Colors.grey.shade100,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      value: loadingProgress.expectedTotalBytes != null
                                          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                          : null,
                                      color: AppColors.emerald700,
                                    ),
                                  ),
                                );
                              },
                            )
                          : const Icon(Icons.eco_rounded, color: AppColors.emerald700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w800, fontSize: 17, color: _farmGreen),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      context.trCategory(product.category).toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(color: _vibrantGreen.withOpacity(0.7), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: Text(
                        product.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500, height: 1.3),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${product.formattedPrice} ETB / ${product.effectiveUnit}',
                      style: GoogleFonts.plusJakartaSans(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.slate900),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
