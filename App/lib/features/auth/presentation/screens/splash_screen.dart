import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/core/widgets/role_aware_home.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/catagories/presentation/providers/category_provider.dart';
import 'onboarding.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Prefetch products, categories and blogs in parallel immediately
    Future.microtask(() {
      try {
        ref.read(productsProvider.future);
        ref.read(categoriesProvider.future);
        ref.read(blogsProvider.future);
      } catch (_) {}
    });

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutBack),
    );

    _fadeController.forward();

    // Smooth splash dwell time: 1.8s for smooth branding experience, then navigate
    const delayMs = kIsWeb ? 1500 : 1900;
    Future.delayed(const Duration(milliseconds: delayMs), _navigateToNextScreen);
  }

  Future<void> _navigateToNextScreen() async {
    try {
      final hasToken = await TokenService.hasToken();
      final onboardingCompleted = await TokenService.isOnboardingCompleted();

      if (!mounted) return;

      final nextScreen = await RoleAwareHome.forColdStart(
        hasToken: hasToken,
        onboardingCompleted: onboardingCompleted,
        onboardingScreen: const OnboardingScreen(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => nextScreen,
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } catch (e) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RoleAwareHome()),
        );
      }
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final bool isCompact = size.height < 720;
    final double logoSize = isCompact ? 145 : 172;

    return Scaffold(
      backgroundColor: const Color(0xFF041B0E),
      body: Stack(
        children: [
          // 1. Full Background Artwork: Deep Forest Gradient, Botanical Leaves, Ethiopian Farmland & Harvest Crate
          Positioned.fill(
            child: Image.asset(
              'assets/images/splash_bg.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => const ColoredBox(color: Color(0xFF062D17)),
            ),
          ),

          // 2. Foreground Branding Content
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  Spacer(flex: isCompact ? 2 : 3),

                  // Circular Glowing Badge with Original Brand Logo Asset
                  ScaleTransition(
                    scale: _scaleAnimation,
                    child: Center(
                      child: Container(
                        width: logoSize,
                        height: logoSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(
                            color: const Color(0xFF6AE28B),
                            width: 3.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF4ADE80).withValues(alpha: 0.55),
                              blurRadius: 36,
                              spreadRadius: 4,
                            ),
                            BoxShadow(
                              color: const Color(0xFF6AE28B).withValues(alpha: 0.30),
                              blurRadius: 65,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(14),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/splash.png',
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => Image.asset(
                              'assets/images/agri_shop_logo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, ___, ____) => const Icon(
                                Icons.eco_rounded,
                                color: Color(0xFF1B8444),
                                size: 68,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: isCompact ? 18 : 26),

                  // Brand Title: "Green Africa Farm"
                  Text(
                    'Green Africa Farm',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isCompact ? 30 : 35,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.3,
                      shadows: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Elegant Botanical Leaf Divider
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 75,
                        height: 1.2,
                        color: const Color(0xFF4ADE80).withValues(alpha: 0.45),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Icon(
                          Icons.eco_rounded,
                          size: 15,
                          color: const Color(0xFF4ADE80).withValues(alpha: 0.90),
                        ),
                      ),
                      Container(
                        width: 75,
                        height: 1.2,
                        color: const Color(0xFF4ADE80).withValues(alpha: 0.45),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Subtitle: "FRESH • ORGANIC • LOCAL"
                  Text(
                    'FRESH  •  ORGANIC  •  LOCAL',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFE2F3E9),
                      letterSpacing: 3.5,
                      shadows: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: isCompact ? 28 : 42),

                  // Smooth Animated Glowing Loading Ring
                  const _SmoothLoadingRing(),

                  const SizedBox(height: 12),

                  // Loading Label
                  Text(
                    'Loading marketplace...',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.2,
                      shadows: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 6,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),

                  Spacer(flex: isCompact ? 5 : 6),

                  // Subtle Version Footer
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '— v 1.0.1 —',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF86EFAC).withValues(alpha: 0.40),
                        fontSize: 11,
                        letterSpacing: 2.2,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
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

/// A smooth animated glowing loading ring with a dark translucent track and bright lime active arc
class _SmoothLoadingRing extends StatefulWidget {
  const _SmoothLoadingRing();

  @override
  State<_SmoothLoadingRing> createState() => _SmoothLoadingRingState();
}

class _SmoothLoadingRingState extends State<_SmoothLoadingRing> with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _rotationController,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4ADE80).withValues(alpha: 0.35),
              blurRadius: 14,
              spreadRadius: 2,
            ),
          ],
        ),
        child: CircularProgressIndicator(
          strokeWidth: 3.2,
          strokeCap: StrokeCap.round,
          backgroundColor: const Color(0xFF134E2A).withValues(alpha: 0.65),
          valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4ADE80)),
        ),
      ),
    );
  }
}
