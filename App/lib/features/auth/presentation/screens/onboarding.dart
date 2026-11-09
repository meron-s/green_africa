import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const Color primaryGreen = Color(0xFF0F5A2F);
  static const Color brandDark = Color(0xFF07381F);
  static const Color textGray = Color(0xFF2C3E50);

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Highland\nFreshness",
      "subtitle": "ETHIOPIAN ORGANICS",
      "desc":
          "Directly from the highlands to your kitchen. Fresh, organic, and chemical-free produce.",
      "hasSwoosh": true,
    },
    {
      "title": "24h Rapid\nSupply",
      "subtitle": "FARM TO TABLE",
      "desc":
          "Our efficient supply chain ensures your produce arrives within 24 hours of harvest.",
      "hasSwoosh": false,
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToHome() async {
    await TokenService.markOnboardingCompleted();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLastPage = _currentPage == _onboardingData.length - 1;
    final size = MediaQuery.of(context).size;
    final logoHeight = (size.height * 0.12).clamp(85.0, 120.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Full-Screen Agricultural Background (Leaves, Sky, Ethiopian Hills, Produce Crate & Waves)
          Positioned.fill(
            child: Image.asset(
              'assets/images/onboarding_bg_clean.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.white),
            ),
          ),

          // 2. Subtle Gradient Overlay for Text Readability without Obscuring Agricultural Artwork
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withValues(alpha: 0.18),
                    Colors.white.withValues(alpha: 0.08),
                    Colors.transparent,
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.28, 0.58, 1.0],
                ),
              ),
            ),
          ),

          // 3. Structured Content Layer (Safe Area Insets Respected Across All Devices)
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Bar: Skip Button Anchored at Top-Right
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 20, left: 20),
                  child: Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: _navigateToHome,
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE2F3E9).withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFC4EAD2),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          "SKIP",
                          style: GoogleFonts.plusJakartaSans(
                            color: primaryGreen,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Logo Near the Upper Section with Exact Original Proportions
                SizedBox(height: (size.height * 0.015).clamp(6.0, 18.0)),
                Center(
                  child: Image.asset(
                    'assets/images/onboarding_logo.png',
                    height: logoHeight,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                SizedBox(height: (size.height * 0.02).clamp(10.0, 22.0)),

                // Clearly Defined Content Carousel (Only Active Slide Visible)
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    clipBehavior: Clip.hardEdge,
                    physics: const BouncingScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemCount: _onboardingData.length,
                    itemBuilder: (context, index) {
                      final data = _onboardingData[index];
                      final bool hasSwoosh = data['hasSwoosh'] as bool;

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 26.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            // Subtitle with Clean Horizontal Dividing Rule
                            Row(
                              children: [
                                Text(
                                  data['subtitle'] as String,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: primaryGreen,
                                    letterSpacing: 2.0,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Container(
                                    height: 1.2,
                                    color: primaryGreen.withValues(alpha: 0.35),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Main Headline Display
                            Text(
                              data['title'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: size.height > 750 ? 36 : 30,
                                fontWeight: FontWeight.w800,
                                color: brandDark,
                                height: 1.08,
                                letterSpacing: -1.0,
                              ),
                            ),

                            // Curved Green Underline Swoosh (Slide 1)
                            if (hasSwoosh) ...[
                              const SizedBox(height: 6),
                              Image.asset(
                                'assets/images/onboarding_swoosh.png',
                                width: 165,
                                fit: BoxFit.contain,
                                alignment: Alignment.centerLeft,
                              ),
                            ],

                            const SizedBox(height: 12),

                            // Description Body Copy
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 340),
                              child: Text(
                                data['desc'] as String,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: size.height > 750 ? 14.5 : 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: textGray,
                                  height: 1.45,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Consistent Bottom Navigation Bar Across All Slides
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 10, 26, 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Pagination Indicators Anchored at Bottom-Left
                      Row(
                        children: List.generate(
                          _onboardingData.length,
                          (index) => AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.only(right: 6),
                            height: 6.5,
                            width: _currentPage == index ? 32 : 6.5,
                            decoration: BoxDecoration(
                              color: _currentPage == index
                                  ? primaryGreen
                                  : const Color(0xFFBFE0CB),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      // Action Button Anchored at Bottom-Right (NEXT / GET STARTED)
                      GestureDetector(
                        onTap: () {
                          if (isLastPage) {
                            _navigateToHome();
                          } else {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOutCubic,
                            );
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: primaryGreen,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: primaryGreen.withValues(alpha: 0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isLastPage ? "GET STARTED" : "NEXT",
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 17,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
