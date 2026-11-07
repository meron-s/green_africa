import 'package:flutter/material.dart';

/// A high-performance, silky smooth shimmer gradient provider.
/// Animates across all descendant [SkeletonBox] widgets simultaneously.
class ShimmerLoading extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final LinearGradient? customGradient;

  const ShimmerLoading({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
    this.customGradient,
  });

  static ShimmerLoadingScope? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ShimmerLoadingScope>();
  }

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShimmerLoadingScope(
          percent: _controller.value,
          customGradient: widget.customGradient,
          child: widget.child,
        );
      },
    );
  }
}

class ShimmerLoadingScope extends InheritedWidget {
  final double percent;
  final LinearGradient? customGradient;

  const ShimmerLoadingScope({
    super.key,
    required this.percent,
    this.customGradient,
    required super.child,
  });

  LinearGradient get gradient {
    if (customGradient != null) return customGradient!;
    // Elegant light slate / soft emerald agricultural shimmer
    return LinearGradient(
      begin: const Alignment(-1.0, -0.3),
      end: const Alignment(1.0, 0.3),
      stops: [
        (percent - 0.35).clamp(0.0, 1.0),
        percent.clamp(0.0, 1.0),
        (percent + 0.35).clamp(0.0, 1.0),
      ],
      colors: const [
        Color(0xFFE2E8F0), // slate-200
        Color(0xFFF8FAFC), // slate-50 / highlight
        Color(0xFFE2E8F0), // slate-200
      ],
    );
  }

  @override
  bool updateShouldNotify(ShimmerLoadingScope oldWidget) {
    return oldWidget.percent != percent;
  }
}

/// A versatile skeleton placeholder container that reacts to an ancestor [ShimmerLoading].
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;
  final EdgeInsetsGeometry? margin;

  const SkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
    this.margin,
  });

  const SkeletonBox.circle({super.key, required double size, this.margin})
    : width = size,
      height = size,
      borderRadius = null,
      shape = BoxShape.circle;

  @override
  Widget build(BuildContext context) {
    final shimmer = ShimmerLoading.of(context);
    final decoration = BoxDecoration(
      shape: shape,
      borderRadius: shape == BoxShape.circle
          ? null
          : (borderRadius ?? BorderRadius.circular(8)),
      gradient: shimmer?.gradient,
      color: shimmer == null ? const Color(0xFFE2E8F0) : null,
    );

    Widget box = Container(
      width: width,
      height: height,
      margin: margin,
      decoration: decoration,
    );

    return box;
  }
}
