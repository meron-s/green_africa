import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/price_range_filter_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

/// Chip beside marketplace search — opens ETB price tier list (live filter).
class MarketplacePriceFilterChip extends ConsumerWidget {
  const MarketplacePriceFilterChip({super.key});

  static void openSheet(BuildContext context) {
    HapticFeedback.lightImpact();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _PriceBucketSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(priceRangeFilterProvider);
    final l10n = AppLocalizations.of(context);
    final label = selection.isActive
        ? (selection.bucket?.shortLabel ?? (l10n?.priceLabel ?? 'Price'))
        : (l10n?.priceLabel ?? formatPriceRangeChipLabel(selection));
    final highlighted = selection.isActive;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => openSheet(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: highlighted
                  ? AppColors.primaryGreen.withValues(alpha: 0.45)
                  : const Color(0xFFE5E7EB),
            ),
            color: highlighted ? AppColors.emerald50 : Colors.white,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 18,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(width: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 88),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: highlighted
                        ? AppColors.primaryGreen
                        : const Color(0xFF374151),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceBucketSheet extends ConsumerWidget {
  const _PriceBucketSheet();

  String _localizedBucketLabel(
    AppLocalizations? l10n,
    MarketplacePriceBucket bucket,
  ) {
    switch (bucket.id) {
      case '0-500':
        return l10n?.priceBucket0To500 ?? bucket.label;
      case '500-1000':
        return l10n?.priceBucket500To1K ?? bucket.label;
      case '1000-5000':
        return l10n?.priceBucket1KTo5K ?? bucket.label;
      case '5000-10000':
        return l10n?.priceBucket5KTo10K ?? bucket.label;
      case '10000-50000':
        return l10n?.priceBucket10KTo50K ?? bucket.label;
      case '50000-plus':
        return l10n?.priceBucket50KPlus ?? bucket.label;
      default:
        return bucket.label;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(priceRangeFilterProvider);
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.paddingOf(context).bottom,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            Text(
              l10n?.priceRange ?? 'Price range',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n?.choosePriceRangeDesc ??
                  'Choose a range (ETB). Products update instantly.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 14),
            _BucketTile(
              label: l10n?.allPrices ?? 'All prices',
              subtitle: l10n?.noPriceFilter ?? 'No price filter',
              isSelected: !selection.isActive,
              onTap: () {
                HapticFeedback.selectionClick();
                ref.read(priceRangeFilterProvider.notifier).clear();
              },
            ),
            const SizedBox(height: 6),
            ...marketplacePriceBuckets.map(
              (bucket) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _BucketTile(
                  label: _localizedBucketLabel(l10n, bucket),
                  isSelected: selection.bucketId == bucket.id,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref
                        .read(priceRangeFilterProvider.notifier)
                        .selectBucket(bucket.id);
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                l10n?.done ?? 'Done',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BucketTile extends StatelessWidget {
  const _BucketTile({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.emerald50 : const Color(0xFFF9FAFB),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primaryGreen.withValues(alpha: 0.5)
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? AppColors.primaryGreen
                            : const Color(0xFF111827),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primaryGreen,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
