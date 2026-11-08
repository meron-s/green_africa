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

  static const Color primaryGreen = Color(0xFF095A2C);
  static const Color brandDark = Color(0xFF0D4726);
  static const Color textGray = Color(0xFF2C3E50);

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Highland\nFreshness",
      "subtitle": "ETHIOPIAN ORGANICS",
      "desc":
          "Directly from the highlands to your kitchen. Fresh, organic, and chemical-free produce.",
      "hasSwoosh": true,
      "buttonInContent": false,
    },
    {
      "title": "24h Rapid\nSupply",
      "subtitle": "FARM TO TABLE",
      "desc":
          "Our efficient supply chain ensures your produce arrives within 24 hours of harvest.",
      "hasSwoosh": false,
      "buttonInContent": true,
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

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Pristine Agricultural Landscape & Wave Background
          Positioned.fill(
            child: Image.asset(
              'assets/images/onboarding_bg_clean.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => const ColoredBox(color: Colors.white),
            ),
          ),

          // 2. Official Brand Logo at Top Center
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: size.height > 750 ? 32 : 16),
                child: Image.asset(
                  'assets/images/onboarding_logo.png',
                  height: size.height > 750 ? 116 : 96,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Image.asset(
                    'assets/images/agri_shop_logo.png',
                    height: 100,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),

          // 3. Floating Glass SKIP Button at Top Right (Slide 1 only)
          if (!isLastPage)
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 10, right: 18),
                  child: GestureDetector(
                    onTap: _navigateToHome,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2F3E9).withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFC4EAD2).withValues(alpha: 0.7),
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
                          color: const Color(0xFF0F5A2F),
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // 4. Content Carousel (Slide 1: Highland Freshness | Slide 2: 24h Rapid Supply)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                top: size.height > 750 ? 175 : 135,
                bottom: size.height > 750 ? 100 : 80,
              ),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemCount: _onboardingData.length,
                itemBuilder: (context, index) {
                  final data = _onboardingData[index];
                  final bool hasSwoosh = data['hasSwoosh'] as bool;
                  final bool buttonInContent = data['buttonInContent'] as bool;

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Subtitle with stylish horizontal dividing rule
                        Row(
                          children: [
                            Text(
                              data['subtitle'] as String,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF136838),
                                letterSpacing: 2.2,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                height: 1.2,
                                color: const Color(0xFF136838).withValues(alpha: 0.35),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Large Headline Display
                        Text(
                          data['title'] as String,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: size.height > 750 ? 38 : 32,
                            fontWeight: FontWeight.w800,
                            color: brandDark,
                            height: 1.12,
                            letterSpacing: -1.2,
                          ),
                        ),

                        // Optional Swoosh Accent (Slide 1)
                        if (hasSwoosh) ...[
                          const SizedBox(height: 8),
                          Image.asset(
                            'assets/images/onboarding_swoosh.png',
                            width: 155,
                            fit: BoxFit.contain,
                            alignment: Alignment.centerLeft,
                            errorBuilder: (_, __, ___) => Container(
                              width: 120,
                              height: 3,
                              decoration: BoxDecoration(
                                color: const Color(0xFF16A34A),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // Description Body Copy
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: buttonInContent ? 310 : 340,
                          ),
                          child: Text(
                            data['desc'] as String,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: textGray.withValues(alpha: 0.88),
                              height: 1.5,
                              letterSpacing: 0.1,
                            ),
                          ),
                        ),

                        // In-Content Action Button (Slide 2: GET STARTED directly under description)
                        if (buttonInContent) ...[
                          const SizedBox(height: 22),
                          GestureDetector(
                            onTap: _navigateToHome,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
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
                                    "GET STARTED",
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
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // 5. Bottom Navigation Controls (Page Indicators & Optional Slide 1 NEXT Button)
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Dynamic Page Indicators matching design
                    Row(
                      children: List.generate(
                        _onboardingData.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.only(right: 6),
                          height: 6.5,
                          width: _currentPage == index ? 32 : 6.5,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? const Color(0xFF0F5A2F)
                                : const Color(0xFFBFE0CB),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),

                    // On Slide 1: Show NEXT button in bottom bar
                    // On Slide 2: Button is placed directly under the description text
                    if (!isLastPage)
                      GestureDetector(
                        onTap: () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 600),
                            curve: Curves.easeInOutCubic,
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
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
                                "NEXT",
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
                      )
                    else
                      const SizedBox.shrink(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
