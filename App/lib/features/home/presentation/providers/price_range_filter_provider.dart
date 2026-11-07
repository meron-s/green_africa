import 'package:flutter_riverpod/flutter_riverpod.dart';

class MarketplacePriceBucket {
  const MarketplacePriceBucket({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.min,
    this.max,
    this.minInclusive = true,
    this.maxInclusive = true,
  });

  final String id;
  final String label;
  final String shortLabel;
  final double min;
  final double? max;
  final bool minInclusive;
  final bool maxInclusive;

  bool includes(double price) {
    if (minInclusive) {
      if (price < min) return false;
    } else {
      if (price <= min) return false;
    }
    if (max == null) return true;
    if (maxInclusive) {
      return price <= max!;
    }
    return price < max!;
  }
}

/// Fixed ETB tiers beside search (Home / Categories).
const marketplacePriceBuckets = <MarketplacePriceBucket>[
  MarketplacePriceBucket(
    id: '0-500',
    label: '0 – 500 ETB',
    shortLabel: '0–500',
    min: 0,
    max: 500,
  ),
  MarketplacePriceBucket(
    id: '500-1000',
    label: '500 – 1,000 ETB',
    shortLabel: '500–1K',
    min: 500,
    max: 1000,
    minInclusive: false,
  ),
  MarketplacePriceBucket(
    id: '1000-5000',
    label: '1,000 – 5,000 ETB',
    shortLabel: '1K–5K',
    min: 1000,
    max: 5000,
    minInclusive: false,
  ),
  MarketplacePriceBucket(
    id: '5000-10000',
    label: '5,000 – 10,000 ETB',
    shortLabel: '5K–10K',
    min: 5000,
    max: 10000,
    minInclusive: false,
  ),
  MarketplacePriceBucket(
    id: '10000-50000',
    label: '10,000 – 50,000 ETB',
    shortLabel: '10K–50K',
    min: 10000,
    max: 50000,
    minInclusive: false,
    maxInclusive: false,
  ),
  MarketplacePriceBucket(
    id: '50000-plus',
    label: '50,000+ ETB',
    shortLabel: '50K+',
    min: 50000,
    max: null,
    minInclusive: true,
  ),
];

MarketplacePriceBucket? marketplacePriceBucketById(String id) {
  for (final bucket in marketplacePriceBuckets) {
    if (bucket.id == id) return bucket;
  }
  return null;
}

class ProductPriceRangeSelection {
  const ProductPriceRangeSelection({
    this.bucketId,
    this.minPrice,
    this.maxPrice,
  });

  /// Selected fixed tier id (see [marketplacePriceBuckets]).
  final String? bucketId;

  /// Legacy slider fields — kept so hot reload stays valid after model changes.
  final double? minPrice;
  final double? maxPrice;

  bool get isActive {
    if (bucketId != null && bucketId!.isNotEmpty) return true;
    return minPrice != null || maxPrice != null;
  }

  MarketplacePriceBucket? get bucket =>
      bucketId == null ? null : marketplacePriceBucketById(bucketId!);

  bool includes(double price) {
    if (!isActive) return true;
    final bucket = this.bucket;
    if (bucket != null) return bucket.includes(price);
    if (minPrice != null && price < minPrice!) return false;
    if (maxPrice != null && price > maxPrice!) return false;
    if (minPrice != null || maxPrice != null) return true;
    return false;
  }

  @override
  bool operator ==(Object other) {
    return other is ProductPriceRangeSelection &&
        other.bucketId == bucketId &&
        other.minPrice == minPrice &&
        other.maxPrice == maxPrice;
  }

  @override
  int get hashCode => Object.hash(bucketId, minPrice, maxPrice);
}

final priceRangeFilterProvider =
    NotifierProvider<ProductPriceRangeNotifier, ProductPriceRangeSelection>(
  ProductPriceRangeNotifier.new,
);

class ProductPriceRangeNotifier extends Notifier<ProductPriceRangeSelection> {
  @override
  ProductPriceRangeSelection build() => const ProductPriceRangeSelection();

  void selectBucket(String bucketId) {
    final next = ProductPriceRangeSelection(
      bucketId: bucketId,
      minPrice: null,
      maxPrice: null,
    );
    if (state == next) return;
    state = next;
  }

  void clear() {
    if (!state.isActive) return;
    state = const ProductPriceRangeSelection();
  }
}

String formatPriceRangeChipLabel(ProductPriceRangeSelection selection) {
  if (!selection.isActive) return 'Price';
  return selection.bucket?.shortLabel ?? 'Price';
}
