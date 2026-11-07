import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/features/saved/presentation/providers/wishlist_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class CustomBottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final Function(int) onTap;

  static const double barContentHeight = 72.0; // 56 bar + 16 top curve / FAB lift

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCountAsync = ref.watch(unreadCountProvider);
    final unreadCount = unreadCountAsync.value ?? 0;

    final savedItems = ref.watch(savedProductsProvider);
    final savedCount = savedItems.length;
    final l10n = AppLocalizations.of(context);

    final bottomPadding = MediaQuery.of(context).padding.bottom;
    const barHeight = 56.0;
    const topElevation = 16.0;
    final totalHeight = barHeight + topElevation + bottomPadding;

    return SizedBox(
      height: totalHeight,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // Curved background shape with drop shadow and top stroke
          Positioned.fill(
            child: CustomPaint(
              painter: _CurvedNavBarPainter(
                topY: topElevation,
                backgroundColor: Colors.white,
                borderColor: const Color(0xFFE5E7EB),
                shadowColor: Colors.black.withValues(alpha: 0.08),
              ),
            ),
          ),

          // Content Row with 4 side items (Saved & Category on left, Messages & Profile on right)
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomPadding,
            height: barHeight,
            child: Row(
              children: [
                // Left Side: Saved (0) & Category (1)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(
                        index: 0,
                        icon: Icons.bookmark_outline_rounded,
                        activeIcon: Icons.bookmark_rounded,
                        label: l10n?.saved ?? "Saved",
                        isSelected: currentIndex == 0,
                        badge: savedCount,
                      ),
                      _buildNavItem(
                        index: 1,
                        icon: Icons.grid_view_outlined,
                        activeIcon: Icons.grid_view_rounded,
                        label: l10n?.categories ?? "Category",
                        isSelected: currentIndex == 1,
                      ),
                    ],
                  ),
                ),

                // Center gap for Home button
                const SizedBox(width: 66),

                // Right Side: Messages (3) & Profile (4)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(
                        index: 3,
                        icon: Icons.chat_bubble_outline_rounded,
                        activeIcon: Icons.chat_bubble_rounded,
                        label: l10n?.messages ?? "Messages",
                        isSelected: currentIndex == 3,
                        badge: unreadCount,
                      ),
                      _buildNavItem(
                        index: 4,
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: l10n?.profile ?? "Profile",
                        isSelected: currentIndex == 4,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Center Elevated Home Button (Index 2)
          Positioned(
            top: 0,
            child: _buildCenterHomeButton(
              isSelected: currentIndex == 2,
              label: l10n?.home ?? "Home",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterHomeButton({
    required bool isSelected,
    required String label,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          onTap(2);
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedScale(
          scale: isSelected ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isSelected
                    ? const [Color(0xFF22C55E), Color(0xFF15803D)]
                    : const [Color(0xFF1B6B48), Color(0xFF135336)],
              ),
              border: Border.all(color: Colors.white, width: 3.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1B6B48).withValues(alpha: isSelected ? 0.45 : 0.30),
                  blurRadius: isSelected ? 12 : 8,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.home_rounded,
                  color: Colors.white,
                  size: isSelected ? 24 : 22,
                ),
                const SizedBox(height: 1),
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isSelected,
    int badge = 0,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap(index);
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox(
          width: 58,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedScale(
                    scale: isSelected ? 1.08 : 1.0,
                    duration: const Duration(milliseconds: 150),
                    child: Icon(
                      isSelected ? activeIcon : icon,
                      color: isSelected ? const Color(0xFF1B6B48) : const Color(0xFF6B7280),
                      size: 21,
                    ),
                  ),
                  if (badge > 0)
                    Positioned(
                      top: -5,
                      right: -8,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 15, minHeight: 15),
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEA580C),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFEA580C).withValues(alpha: 0.4),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          badge > 99 ? '99+' : badge.toString(),
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 8.5,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? const Color(0xFF1B6B48) : const Color(0xFF6B7280),
                  height: 1.1,
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(top: 2),
                width: isSelected ? 4 : 0,
                height: isSelected ? 4 : 0,
                decoration: const BoxDecoration(
                  color: Color(0xFF1B6B48),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvedNavBarPainter extends CustomPainter {
  final double topY;
  final Color backgroundColor;
  final Color borderColor;
  final Color shadowColor;

  _CurvedNavBarPainter({
    required this.topY,
    required this.backgroundColor,
    required this.borderColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w / 2;

    const cornerRadius = 22.0;
    const notchRadius = 31.0;
    const notchDepth = 22.0;
    const s1 = 12.0;

    final path = Path();
    // Rounded top-left
    path.moveTo(0, topY + cornerRadius);
    path.quadraticBezierTo(0, topY, cornerRadius, topY);

    // Left flat edge
    path.lineTo(centerX - notchRadius - s1, topY);

    // Smooth circular cradle notch curve
    path.cubicTo(
      centerX - notchRadius,
      topY,
      centerX - notchRadius + 4,
      topY + notchDepth,
      centerX,
      topY + notchDepth,
    );
    path.cubicTo(
      centerX + notchRadius - 4,
      topY + notchDepth,
      centerX + notchRadius,
      topY,
      centerX + notchRadius + s1,
      topY,
    );

    // Right flat edge
    path.lineTo(w - cornerRadius, topY);

    // Rounded top-right
    path.quadraticBezierTo(w, topY, w, topY + cornerRadius);

    // Down to bottom
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();

    // Soft drop shadow
    canvas.drawShadow(path, shadowColor, 10.0, false);

    // Solid background
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, bgPaint);

    // Subtle top border stroke
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final borderPath = Path();
    borderPath.moveTo(0, topY + cornerRadius);
    borderPath.quadraticBezierTo(0, topY, cornerRadius, topY);
    borderPath.lineTo(centerX - notchRadius - s1, topY);
    borderPath.cubicTo(
      centerX - notchRadius,
      topY,
      centerX - notchRadius + 4,
      topY + notchDepth,
      centerX,
      topY + notchDepth,
    );
    borderPath.cubicTo(
      centerX + notchRadius - 4,
      topY + notchDepth,
      centerX + notchRadius,
      topY,
      centerX + notchRadius + s1,
      topY,
    );
    borderPath.lineTo(w - cornerRadius, topY);
    borderPath.quadraticBezierTo(w, topY, w, topY + cornerRadius);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _CurvedNavBarPainter oldDelegate) {
    return oldDelegate.topY != topY ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
