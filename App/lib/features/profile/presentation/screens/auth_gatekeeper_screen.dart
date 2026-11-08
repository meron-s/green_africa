import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'profile_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/login_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/signup_screen.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/bottom_nav_visibility_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/presentation/widgets/home_bottom_nav.dart';
import 'package:ecommerce_app_1/core/widgets/sliding_marketplace_bottom_nav.dart';

class AuthGatekeeperScreen extends ConsumerWidget {
  const AuthGatekeeperScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authProvider);

    return authAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF168442))),
      ),
      error: (_, __) => const ProfileScreen(),
      data: (user) => user != null ? const ProfileScreen() : const _GuestProfileView(),
    );
  }
}

class _GuestProfileView extends ConsumerWidget {
  const _GuestProfileView();

  static const Color primaryGreen = Color(0xFF168442);
  static const Color darkGreen = Color(0xFF075C32);
  static const Color lightGreen = Color(0xFFE9F7EC);
  static const Color greenBorder = Color(0xFFC7EBD0);
  static const Color titleColor = Color(0xFF112F1F);
  static const Color textMuted = Color(0xFF355E44);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final topPadding = MediaQuery.paddingOf(context).top;
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final navHeight = SlidingMarketplaceBottomNav.totalHeight(context);

    // Ensure bottom navigation bar is visible
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bottomNavVisibleProvider.notifier).show();
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. HERO HEADER AREA (Landscape Image + Wave Transition + Logo Badge + Bell)
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.topCenter,
                  children: [
                    // Farm landscape image with curved transition at bottom
                    SizedBox(
                      height: 220 + topPadding,
                      width: double.infinity,
                      child: Image.asset(
                        'assets/images/profile_hero_farm.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                    ),

                    // Top-right notification bell button
                    Positioned(
                      top: topPadding + 10,
                      right: 18,
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'No new notifications',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                backgroundColor: darkGreen,
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 2),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.12),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.notifications_rounded,
                              color: primaryGreen,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Circular Logo Container overlapping the hero section
                    Positioned(
                      bottom: -52,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: primaryGreen,
                              width: 3.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: darkGreen.withValues(alpha: 0.16),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(
                            'assets/images/favi1.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Spacing to clear the 52px overlapping circular badge
                const SizedBox(height: 60),

                // 2. BRANDING: Title and Tagline
                Text(
                  'Green Africa Farm',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 36,
                      height: 2,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Connect • Order • Grow',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: primaryGreen,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 36,
                      height: 2,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // 3. WELCOME INFORMATION CARD
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: greenBorder,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryGreen.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Agriculture / Handshake Icon
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.handshake_rounded,
                            size: 34,
                            color: primaryGreen,
                          ),
                        ),
                        Container(
                          width: 1.2,
                          height: 42,
                          margin: const EdgeInsets.symmetric(horizontal: 14),
                          color: const Color(0xFFBBE1C5),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n?.welcomeToGreenAfrica ?? 'Welcome to Green Africa Farm',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: darkGreen,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n?.signInToAccess ??
                                    'Sign in to access your account, orders, and addresses.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: textMuted,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // 4. MAIN ACTION BUTTONS
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Action 1: Sign In (Full-width green button)
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginScreen()),
                            );
                          },
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [primaryGreen, Color(0xFF0E6B34)],
                              ),
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: primaryGreen.withValues(alpha: 0.32),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.login_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                const Spacer(),
                                Text(
                                  l10n?.signIn ?? 'Sign In',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Action 2: Create Account (Full-width white button, green border)
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const SignupScreen()),
                            );
                          },
                          child: Container(
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: primaryGreen,
                                width: 2.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.person_add_rounded,
                                  color: primaryGreen,
                                  size: 22,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  l10n?.createAccount ?? 'Create Account',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: primaryGreen,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Divider: OR SELL WITH US
                      Row(
                        children: [
                          const Expanded(
                            child: Divider(
                              color: Color(0xFFCBD5E1),
                              thickness: 1,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              l10n?.orSellWithUs ?? 'OR SELL WITH US',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.2,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                          ),
                          const Expanded(
                            child: Divider(
                              color: Color(0xFFCBD5E1),
                              thickness: 1,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Action 3: Merchant Portal (Light-green rounded button)
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(initialIsMerchant: true),
                              ),
                            );
                          },
                          child: Container(
                            height: 64,
                            decoration: BoxDecoration(
                              color: lightGreen,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: greenBorder,
                                width: 1.2,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.storefront_rounded,
                                    color: primaryGreen,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n?.merchantPortalBtn ?? 'Merchant Portal',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: darkGreen,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Sign In / Register',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: primaryGreen,
                                      ),
                                    ),
                                  ],
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.chevron_right_rounded,
                                  color: primaryGreen,
                                  size: 22,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // 5. BOTTOM ROLLING HILLS FARM ILLUSTRATION
                Image.asset(
                  'assets/images/profile_bottom_farm.png',
                  width: double.infinity,
                  height: 90,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),

                // Spacing so bottom nav never covers content
                SizedBox(height: navHeight + bottomPadding + 16),
              ],
            ),
          ),
        ),
      ),
      // Standalone fallback: if pushed directly as a route outside HomePage
      bottomNavigationBar: canPop
          ? CustomBottomNavBar(
              currentIndex: 4,
              onTap: (index) {
                ref.read(bottomNavIndexProvider.notifier).set(index);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            )
          : null,
    );
  }
}
