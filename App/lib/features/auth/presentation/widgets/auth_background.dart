import 'package:flutter/material.dart';

/// Clean, modern agricultural marketplace authentication background.
/// Features a pristine white to very light-green gradient with a subtle
/// forest-green glow and gentle organic agricultural curves at the base,
/// completely replacing the old oversized geometric circles.
class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.45, 1.0],
          colors: [
            Color(0xFFFFFFFF), // Crisp pure white top
            Color(0xFFF7FAF8), // Very soft airy tint
            Color(0xFFEBF4EE), // Gentle pale agricultural sage green
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Subtle agricultural ambient gradient overlays
          const Positioned.fill(
            child: CustomPaint(
              painter: _SubtleAgriculturalAtmospherePainter(),
            ),
          ),
          // Content layer
          Positioned.fill(
            child: child,
          ),
        ],
      ),
    );
  }
}

class _SubtleAgriculturalAtmospherePainter extends CustomPainter {
  const _SubtleAgriculturalAtmospherePainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    // 1. Subtle top-right sunlit forest glow
    final topGlowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.9),
        radius: 0.9,
        colors: [
          const Color(0xFF176B3A).withValues(alpha: 0.045),
          const Color(0xFF2D6A4F).withValues(alpha: 0.02),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), topGlowPaint);

    // 2. Soft rolling agricultural hill silhouette at the very bottom
    final hillPaint1 = Paint()
      ..color = const Color(0xFF176B3A).withValues(alpha: 0.035)
      ..style = PaintingStyle.fill;

    final hillPath1 = Path();
    hillPath1.moveTo(0, size.height * 0.92);
    hillPath1.cubicTo(
      size.width * 0.25,
      size.height * 0.88,
      size.width * 0.45,
      size.height * 0.96,
      size.width * 0.75,
      size.height * 0.91,
    );
    hillPath1.cubicTo(
      size.width * 0.88,
      size.height * 0.89,
      size.width * 0.96,
      size.height * 0.93,
      size.width,
      size.height * 0.92,
    );
    hillPath1.lineTo(size.width, size.height);
    hillPath1.lineTo(0, size.height);
    hillPath1.close();
    canvas.drawPath(hillPath1, hillPaint1);

    final hillPaint2 = Paint()
      ..color = const Color(0xFF2D6A4F).withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    final hillPath2 = Path();
    hillPath2.moveTo(0, size.height * 0.95);
    hillPath2.cubicTo(
      size.width * 0.3,
      size.height * 0.97,
      size.width * 0.6,
      size.height * 0.91,
      size.width,
      size.height * 0.95,
    );
    hillPath2.lineTo(size.width, size.height);
    hillPath2.lineTo(0, size.height);
    hillPath2.close();
    canvas.drawPath(hillPath2, hillPaint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
