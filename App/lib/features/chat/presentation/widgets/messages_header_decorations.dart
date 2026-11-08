import 'package:flutter/material.dart';

/// Top header background with soft organic light-green wash and 3 botanical leaves
class MessagesHeaderWavePainter extends CustomPainter {
  const MessagesHeaderWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Organic gentle curved wash at the top
    final Path washPath = Path()
      ..lineTo(0, size.height * 0.70)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.05,
        size.width,
        size.height * 0.70,
      )
      ..lineTo(size.width, 0)
      ..close();

    final Paint washPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFEAF8ED),
          Color(0xFFF3FBF5),
          Color(0x00FFFFFF),
        ],
        stops: [0.0, 0.75, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(washPath, washPaint);

    // 2. Three botanical green leaves on the upper-left
    const double originX = 18.0;
    const double originY = 10.0;

    final Paint leafPaint = Paint()
      ..color = const Color(0xFF2A8B4F)
      ..style = PaintingStyle.fill;

    final Paint leafHighlightPaint = Paint()
      ..color = const Color(0xFF4DB677)
      ..style = PaintingStyle.fill;

    // Leaf 1: pointing diagonally upward-right
    _drawLeaf(canvas, originX + 14, originY + 12, 30, 15, -0.68, leafPaint, leafHighlightPaint);

    // Leaf 2: pointing rightward
    _drawLeaf(canvas, originX + 22, originY + 29, 32, 16, -0.18, leafPaint, leafHighlightPaint);

    // Leaf 3: smaller leaf curving downward-right
    _drawLeaf(canvas, originX + 15, originY + 44, 24, 12, 0.42, leafPaint, leafHighlightPaint);
  }

  void _drawLeaf(
    Canvas canvas,
    double cx,
    double cy,
    double length,
    double width,
    double angleRad,
    Paint mainPaint,
    Paint highlightPaint,
  ) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angleRad);

    // Leaf contour
    final Path leafPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.45, -width * 0.55, length, 0)
      ..quadraticBezierTo(length * 0.45, width * 0.55, 0, 0)
      ..close();

    canvas.drawPath(leafPath, mainPaint);

    // Upper highlight for realistic botanical depth
    final Path highlightPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(length * 0.45, -width * 0.55, length, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(highlightPath, highlightPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The modern Green Africa Farm chat illustration with two speech bubbles, dots, and speed ticks
class MessagesChatIllustration extends StatelessWidget {
  final double width;
  final double height;

  const MessagesChatIllustration({
    super.key,
    this.width = 240,
    this.height = 180,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: const CustomPaint(
        painter: _MessagesChatIllustrationPainter(),
      ),
    );
  }
}

class _MessagesChatIllustrationPainter extends CustomPainter {
  const _MessagesChatIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 240.0;

    // 1. SECONDARY (BACKGROUND) CHAT BUBBLE: Light Mint Green (#C7E8D2)
    final Paint bgBubblePaint = Paint()
      ..color = const Color(0xFFC7E8D2)
      ..style = PaintingStyle.fill;

    final RRect bgRRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(95 * scale, 34 * scale, 126 * scale, 94 * scale),
      Radius.circular(28 * scale),
    );

    final Path bgPath = Path()..addRRect(bgRRect);

    // Tail of background bubble (pointing bottom-right)
    final Path bgTail = Path()
      ..moveTo(186 * scale, 116 * scale)
      ..quadraticBezierTo(204 * scale, 134 * scale, 216 * scale, 142 * scale)
      ..quadraticBezierTo(204 * scale, 126 * scale, 198 * scale, 108 * scale)
      ..close();

    bgPath.addPath(bgTail, Offset.zero);
    canvas.drawPath(bgPath, bgBubblePaint);

    // 2. PRIMARY (FOREGROUND) CHAT BUBBLE: Rich Forest Green Gradient (#168442 to #075C32)
    final Rect fgRect = Rect.fromLTWH(38 * scale, 24 * scale, 138 * scale, 104 * scale);
    final Paint fgBubblePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF1BA754),
          Color(0xFF075C32),
        ],
      ).createShader(fgRect)
      ..style = PaintingStyle.fill;

    final RRect fgRRect = RRect.fromRectAndRadius(
      fgRect,
      Radius.circular(30 * scale),
    );

    final Path fgPath = Path()..addRRect(fgRRect);

    // Tail of foreground bubble (pointing bottom-left)
    final Path fgTail = Path()
      ..moveTo(66 * scale, 116 * scale)
      ..quadraticBezierTo(48 * scale, 132 * scale, 40 * scale, 146 * scale)
      ..quadraticBezierTo(54 * scale, 134 * scale, 80 * scale, 120 * scale)
      ..close();

    fgPath.addPath(fgTail, Offset.zero);
    canvas.drawPath(fgPath, fgBubblePaint);

    // 3. THREE CRISP WHITE CIRCULAR DOTS (•••)
    final Paint dotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final double dotsY = (24 + 104 / 2) * scale;
    final double middleDotX = (38 + 138 / 2) * scale;
    final double dotRadius = 6.2 * scale;
    final double dotSpacing = 20.0 * scale;

    canvas.drawCircle(Offset(middleDotX - dotSpacing, dotsY), dotRadius, dotPaint);
    canvas.drawCircle(Offset(middleDotX, dotsY), dotRadius, dotPaint);
    canvas.drawCircle(Offset(middleDotX + dotSpacing, dotsY), dotRadius, dotPaint);

    // 4. THREE RADIATING SPEED / MOTION ACCENT DASHES AT TOP LEFT
    final Paint dashPaint = Paint()
      ..color = const Color(0xFF168442)
      ..strokeWidth = 3.6 * scale
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Upper dash (angled ~45 deg)
    canvas.drawLine(
      Offset(34 * scale, 23 * scale),
      Offset(43 * scale, 33 * scale),
      dashPaint,
    );

    // Middle dash (horizontal with slight tilt)
    canvas.drawLine(
      Offset(23 * scale, 44 * scale),
      Offset(35 * scale, 46 * scale),
      dashPaint,
    );

    // Lower dash (angled ~ -30 deg)
    canvas.drawLine(
      Offset(28 * scale, 65 * scale),
      Offset(38 * scale, 58 * scale),
      dashPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
