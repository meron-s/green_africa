import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';

/// Renders the signature admin-react organic background featuring:
/// - Subtle dot-grid field (28px spacing)
/// - Organic dual-tone forest green blob (top-left)
/// - Organic dual-tone terracotta orange blob (bottom-right)
/// - Delicate curved botanical vein lines
class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: ClipRect(
        child: Stack(
          children: [
            // Custom painted background layer
            const Positioned.fill(
              child: CustomPaint(
                painter: _AuthBackgroundPainter(),
              ),
            ),
            // Foreground scrollable form content
            Positioned.fill(
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthBackgroundPainter extends CustomPainter {
  const _AuthBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Dot Field Background (radial pattern, 28px spacing)
    final dotPaint = Paint()
      ..color = const Color(0xFF181712).withValues(alpha: 0.035)
      ..style = PaintingStyle.fill;

    const double spacing = 28.0;
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
      }
    }

    // 2. Organic Green Blob (Top-Left)
    // Modeled after admin-react: bg-[#2F6B3A] with inner highlight bg-[#E4EFDD]
    final greenOuterPaint = Paint()
      ..color = const Color(0xFF2F6B3A).withValues(alpha: 0.95)
      ..style = PaintingStyle.fill;

    final greenInnerPaint = Paint()
      ..color = const Color(0xFFE4EFDD).withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    // Green outer organic blob path
    final double greenSize = (size.width * 0.95).clamp(320.0, 560.0);
    final greenCenter = Offset(-size.width * 0.12, -size.height * 0.05);

    final greenPath = Path();
    greenPath.moveTo(greenCenter.dx + greenSize * 0.2, greenCenter.dy);
    greenPath.cubicTo(
      greenCenter.dx + greenSize * 0.7,
      greenCenter.dy - greenSize * 0.1,
      greenCenter.dx + greenSize * 0.85,
      greenCenter.dy + greenSize * 0.45,
      greenCenter.dx + greenSize * 0.65,
      greenCenter.dy + greenSize * 0.8,
    );
    greenPath.cubicTo(
      greenCenter.dx + greenSize * 0.45,
      greenCenter.dy + greenSize * 1.05,
      greenCenter.dx - greenSize * 0.05,
      greenCenter.dy + greenSize * 0.95,
      greenCenter.dx - greenSize * 0.1,
      greenCenter.dy + greenSize * 0.55,
    );
    greenPath.cubicTo(
      greenCenter.dx - greenSize * 0.15,
      greenCenter.dy + greenSize * 0.25,
      greenCenter.dx - greenSize * 0.05,
      greenCenter.dy + greenSize * 0.05,
      greenCenter.dx + greenSize * 0.2,
      greenCenter.dy,
    );
    greenPath.close();
    canvas.drawPath(greenPath, greenOuterPaint);

    // Green inner highlight
    final greenInnerPath = Path();
    final innerCenter = greenCenter + Offset(greenSize * 0.12, greenSize * 0.15);
    final double innerSize = greenSize * 0.65;
    greenInnerPath.addOval(
      Rect.fromCenter(
        center: innerCenter,
        width: innerSize,
        height: innerSize * 0.85,
      ),
    );
    canvas.drawPath(greenInnerPath, greenInnerPaint);

    // 3. Organic Orange Blob (Bottom-Right)
    // Modeled after admin-react: bg-[#E27331] with inner highlight bg-[#FBE3CF]
    final orangeOuterPaint = Paint()
      ..color = AppColors.primaryGreen.withValues(alpha: 0.95)
      ..style = PaintingStyle.fill;

    final orangeInnerPaint = Paint()
      ..color = const Color(0xFFFBE3CF).withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final double orangeSize = (size.width * 0.90).clamp(300.0, 520.0);
    final orangeCenter = Offset(size.width * 0.95, size.height * 0.98);

    final orangePath = Path();
    orangePath.moveTo(orangeCenter.dx - orangeSize * 0.2, orangeCenter.dy);
    orangePath.cubicTo(
      orangeCenter.dx - orangeSize * 0.7,
      orangeCenter.dy + orangeSize * 0.1,
      orangeCenter.dx - orangeSize * 0.85,
      orangeCenter.dy - orangeSize * 0.45,
      orangeCenter.dx - orangeSize * 0.65,
      orangeCenter.dy - orangeSize * 0.8,
    );
    orangePath.cubicTo(
      orangeCenter.dx - orangeSize * 0.45,
      orangeCenter.dy - orangeSize * 1.05,
      orangeCenter.dx + orangeSize * 0.05,
      orangeCenter.dy - orangeSize * 0.95,
      orangeCenter.dx + orangeSize * 0.1,
      orangeCenter.dy - orangeSize * 0.55,
    );
    orangePath.cubicTo(
      orangeCenter.dx + orangeSize * 0.15,
      orangeCenter.dy - orangeSize * 0.25,
      orangeCenter.dx + orangeSize * 0.05,
      orangeCenter.dy - orangeSize * 0.05,
      orangeCenter.dx - orangeSize * 0.2,
      orangeCenter.dy,
    );
    orangePath.close();
    canvas.drawPath(orangePath, orangeOuterPaint);

    // Orange inner highlight
    final orangeInnerPath = Path();
    final orangeInnerCenter = orangeCenter + Offset(-orangeSize * 0.1, -orangeSize * 0.12);
    final double orangeInnerSize = orangeSize * 0.65;
    orangeInnerPath.addOval(
      Rect.fromCenter(
        center: orangeInnerCenter,
        width: orangeInnerSize,
        height: orangeInnerSize * 0.85,
      ),
    );
    canvas.drawPath(orangeInnerPath, orangeInnerPaint);

    // 4. Decorative Vein Lines
    // Modeled after admin-react curved paths: opacity 0.08, stroke 1.0
    final veinPaint = Paint()
      ..color = const Color(0xFF181712).withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final veinPath1 = Path();
    veinPath1.moveTo(size.width * 0.05, size.height * 0.10);
    veinPath1.quadraticBezierTo(
      size.width * 0.35,
      size.height * 0.18,
      size.width * 0.42,
      size.height * 0.35,
    );
    veinPath1.quadraticBezierTo(
      size.width * 0.48,
      size.height * 0.55,
      size.width * 0.75,
      size.height * 0.62,
    );
    canvas.drawPath(veinPath1, veinPaint);

    final veinPath2 = Path();
    veinPath2.moveTo(size.width * 0.12, size.height * 0.15);
    veinPath2.quadraticBezierTo(
      size.width * 0.28,
      size.height * 0.25,
      size.width * 0.24,
      size.height * 0.40,
    );
    canvas.drawPath(veinPath2, veinPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
