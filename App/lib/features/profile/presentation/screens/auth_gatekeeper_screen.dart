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
    final mediaQuery = MediaQuery.of(context);
    final topPadding = mediaQuery.padding.top;
    final bottomPadding = mediaQuery.padding.bottom;
    final screenHeight = mediaQuery.size.height;
    final screenWidth = mediaQuery.size.width;
    final navHeight = SlidingMarketplaceBottomNav.totalHeight(context);
    final isCompact = screenHeight < 720 || screenWidth < 360;

    // Ensure bottom navigation bar is visible
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bottomNavVisibleProvider.notifier).show();
    });

    final heroHeight = (screenHeight * 0.22).clamp(150.0, 205.0) + topPadding;
    final badgeDiameter = isCompact ? 90.0 : 100.0;

    return ColoredBox(
      color: Colors.white,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.zero,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. HERO HEADER AREA: Full-width farm landscape + Seamless Anchored Badge
                    SizedBox(
                      height: heroHeight + (badgeDiameter / 2),
                      width: double.infinity,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          // Edge-to-edge landscape farm image extending into status bar
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            height: heroHeight,
                            child: Image.asset(
                              'assets/images/profile_hero_farm.png',
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                              errorBuilder: (_, __, ___) => Container(
                                color: primaryGreen,
                                height: heroHeight,
                              ),
                            ),
                          ),

                          // Subtle vignette at bottom edge of image for contrast
                          Positioned(
                            left: 0,
                            right: 0,
                            top: heroHeight - 32,
                            height: 32,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.12),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // Circular Logo Badge (50% overlapping image, 50% overlapping body)
                          Positioned(
                            top: heroHeight - (badgeDiameter / 2),
                            child: Container(
                              width: badgeDiameter,
                              height: badgeDiameter,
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
                              padding: EdgeInsets.all(isCompact ? 10 : 12),
                              child: Image.asset(
                                'assets/images/favi1.png',
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => Image.asset(
                                  'assets/images/icon.png',
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          ),

                          // Back button if screen is pushed directly as a sub-route
                          if (canPop)
                            Positioned(
                              top: topPadding + 8,
                              left: 14,
                              child: Material(
                                color: Colors.black.withValues(alpha: 0.35),
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => Navigator.pop(context),
                                  child: const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    SizedBox(height: isCompact ? 10 : 14),

                    // 2. BRANDING: Title and Tagline
                    Text(
                      'Green Africa Farm',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: isCompact ? 22 : 25,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 32,
                          height: 2,
                          decoration: BoxDecoration(
                            color: primaryGreen,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Connect • Order • Grow',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: isCompact ? 12 : 13,
                            fontWeight: FontWeight.w700,
                            color: primaryGreen,
                            letterSpacing: 0.4,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 32,
                          height: 2,
                          decoration: BoxDecoration(
                            color: primaryGreen,
                            borderRadius: BorderRadius.circular(1),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: isCompact ? 14 : 18),

                    // 3. WELCOME INFORMATION CARD
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: isCompact ? 11 : 14,
                            ),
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
                                Container(
                                  width: 42,
                                  height: 42,
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.handshake_rounded,
                                    size: 32,
                                    color: primaryGreen,
                                  ),
                                ),
                                Container(
                                  width: 1.2,
                                  height: 38,
                                  margin: const EdgeInsets.symmetric(horizontal: 12),
                                  color: const Color(0xFFBBE1C5),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n?.welcomeToGreenAfrica ?? 'Welcome to Green Africa Farm',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: isCompact ? 13.5 : 14.5,
                                          fontWeight: FontWeight.w800,
                                          color: darkGreen,
                                          height: 1.2,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        l10n?.signInToAccess ??
                                            'Sign in to access your account, orders, and addresses.',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: isCompact ? 11.5 : 12,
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
                      ),
                    ),

                    SizedBox(height: isCompact ? 14 : 18),

                    // 4. MAIN ACTION BUTTONS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            children: [
                              // Action 1: Sign In (Full-width green button)
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryGreen,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shadowColor: primaryGreen.withValues(alpha: 0.30),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.login_rounded,
                                        size: 22,
                                      ),
                                      const Spacer(),
                                      Text(
                                        l10n?.signIn ?? 'Sign In',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      const Spacer(),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Action 2: Create Account (Full-width white button, green border)
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () {
                                    HapticFeedback.lightImpact();
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const SignupScreen()),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: primaryGreen,
                                    side: const BorderSide(
                                      color: primaryGreen,
                                      width: 2.0,
                                    ),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(26),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.person_add_rounded,
                                        size: 21,
                                        color: primaryGreen,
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
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Spacer expands on tall screens to anchor bottom illustration
                    const Spacer(),
                    const SizedBox(height: 8),

                    // 5. BOTTOM ROLLING HILLS FARM ILLUSTRATION
                    Image.asset(
                      'assets/images/profile_bottom_farm.png',
                      width: double.infinity,
                      height: (screenHeight * 0.09).clamp(55.0, 85.0),
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      errorBuilder: (_, __, ___) => const SizedBox(height: 12),
                    ),

                    // Respect bottom navigation bar and Android gesture/nav safe area
                    SizedBox(height: navHeight + bottomPadding),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
