import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/utils/product_grid_metrics.dart';
import 'package:ecommerce_app_1/core/widgets/shimmer_loading.dart';

class HomeProductGridSkeleton extends StatelessWidget {
  const HomeProductGridSkeleton({super.key});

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
          // Content Skeleton
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SkeletonBox(
                  width: 72,
                  height: 14,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 6),
                SkeletonBox(
                  width: double.infinity,
                  height: 12,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 4),
                SkeletonBox(
                  width: 100,
                  height: 12,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 8),
                SkeletonBox(
                  width: 80,
                  height: 10,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HomeProductsFeedSkeleton extends StatelessWidget {
  final int count;

  const HomeProductsFeedSkeleton({super.key, this.count = 6});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ProductGridMetrics.horizontalPadding,
      ),
      child: ShimmerLoading(
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: count,
          gridDelegate: ProductGridMetrics.delegate(
            context,
            reservedTop: 470,
            reservedBottom: 100,
          ),
          itemBuilder: (context, index) => const HomeProductGridSkeleton(),
        ),
      ),
    );
  }
}
