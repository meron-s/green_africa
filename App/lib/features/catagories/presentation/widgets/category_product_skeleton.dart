import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/core/widgets/shimmer_loading.dart';
import '../providers/category_provider.dart';

/// Skeleton card for the List/Rectangle view (matching CategoryProductCard layout)
class CategoryProductListSkeleton extends StatelessWidget {
  const CategoryProductListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2EBE3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Image Skeleton
          SkeletonBox(
            width: 112,
            height: 98,
            borderRadius: BorderRadius.circular(12),
          ),
          const SizedBox(width: 12),
          // Content Skeleton
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Price bar
                  SkeletonBox(
                    width: 75,
                    height: 16,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 8),
                  // Title line 1
                  SkeletonBox(
                    width: double.infinity,
                    height: 13,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 6),
                  // Title line 2
                  SkeletonBox(
                    width: 130,
                    height: 13,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  const SizedBox(height: 10),
                  // Category tag & bookmark placeholder
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SkeletonBox(
                        width: 90,
                        height: 11,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      SkeletonBox(
                        width: 18,
                        height: 18,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Skeleton card for the Grid view (matching CompactProductCard layout)
class CategoryProductGridSkeleton extends StatelessWidget {
  const CategoryProductGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Image Skeleton
          Expanded(
            flex: 22,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(10),
              ),
              child: const SkeletonBox(
                width: double.infinity,
                height: double.infinity,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SkeletonBox(width: 72, height: 14, borderRadius: BorderRadius.circular(4)),
                const SizedBox(height: 6),
                SkeletonBox(width: double.infinity, height: 12, borderRadius: BorderRadius.circular(4)),
                const SizedBox(height: 4),
                SkeletonBox(width: 100, height: 12, borderRadius: BorderRadius.circular(4)),
                const SizedBox(height: 8),
                SkeletonBox(width: 80, height: 10, borderRadius: BorderRadius.circular(3)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper function to build Category Product Skeleton Slivers
List<Widget> buildCategorySkeletonSlivers(
  BuildContext context,
  ViewType viewType, {
  int count = 6,
}) {
  if (viewType == ViewType.rectangle) {
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: ShimmerLoading(child: CategoryProductListSkeleton()),
            ),
            childCount: count,
          ),
        ),
      ),
    ];
  }

  return [
    SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      sliver: SliverGrid(
        gridDelegate: ProductGridMetrics.delegate(
          context,
          reservedTop: 300,
          reservedBottom: 92,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) =>
              const ShimmerLoading(child: CategoryProductGridSkeleton()),
          childCount: count,
        ),
      ),
    ),
  ];
}
