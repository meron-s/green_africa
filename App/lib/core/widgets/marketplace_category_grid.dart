import 'package:flutter/material.dart';

/// Category chips in up to [crossAxisCount] columns — height grows with row count only.
class MarketplaceCategoryGrid extends StatelessWidget {
  const MarketplaceCategoryGrid({
    super.key,
    required this.children,
    this.crossAxisCount = 4,
    this.rowSpacing = 10,
  });

  final List<Widget> children;
  final int crossAxisCount;
  final double rowSpacing;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    final columns = crossAxisCount.clamp(1, 8);
    final rows = <Widget>[];

    for (var i = 0; i < children.length; i += columns) {
      final end = i + columns > children.length ? children.length : i + columns;
      final chunk = children.sublist(i, end);

      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var j = 0; j < columns; j++)
              Expanded(
                child: j < chunk.length
                    ? chunk[j]
                    : const SizedBox.shrink(),
              ),
          ],
        ),
      );

      if (end < children.length) {
        rows.add(SizedBox(height: rowSpacing));
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}
