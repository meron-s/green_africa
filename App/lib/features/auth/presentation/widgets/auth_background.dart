import 'package:flutter/material.dart';

/// Premium agricultural marketplace authentication background.
/// Uses the official Green Africa Farm farm-and-mountain landscape
/// image (with lush orchards, rolling hills, and fresh harvest) as the
/// backdrop for the centered authentication card.
class AuthBackground extends StatelessWidget {
  final Widget child;

  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Farm-to-market landscape background image
        Image.asset(
          'assets/images/login_bg.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
          errorBuilder: (_, __, ___) => Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFFFFF),
                  Color(0xFFF4FAF5),
                  Color(0xFFE8F3EB),
                ],
              ),
            ),
          ),
        ),

        // 2. Subtle ambient veil for clarity
        Container(
          color: Colors.white.withValues(alpha: 0.04),
        ),

        // 3. Foreground content
        Positioned.fill(
          child: child,
        ),
      ],
    );
  }
}
