import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  late AnimationController _shinyController;
  int _currentPage = 0;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Highland\nFreshness",
      "subtitle": "ETHIOPIAN ORGANICS",
      "desc": "Directly from the highlands to your kitchen. Fresh, organic, and chemical-free produce.",
      "path": "assets/images/splash.png",
      "accent": const Color(0xFF1B8444),
    },
    {
      "title": "24h Rapid\nSupply",
      "subtitle": "FARM TO TABLE",
      "desc": "Our efficient supply chain ensures your produce arrives within 24 hours of harvest.",
      "path": "assets/images/agri_shop_logo.png",
      "accent": const Color(0xFF4CAF50),
    },
  ];

  @override
  void initState() {
    super.initState();
    _shinyController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _shinyController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // Centralized navigation function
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
    final Color currentAccent = _onboardingData[_currentPage]['accent'] as Color;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Dynamic Mesh-style Background
          _buildDynamicBackground(currentAccent),

          // 2. Main Content
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              return _buildPage(
                title: _onboardingData[index]['title']!,
                subtitle: _onboardingData[index]['subtitle']!,
                desc: _onboardingData[index]['desc']!,
                assetPath: _onboardingData[index]['path']!,
                accent: _onboardingData[index]['accent'] as Color,
              );
            },
          ),

          // 3. Floating Glass Header (Skip Button)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_currentPage != _onboardingData.length - 1)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        color: Colors.black.withOpacity(0.06),
                        child: TextButton(
                          onPressed: _navigateToHome, // Linked to Home
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.black87,
                          ),
                          child: const Text(
                            "SKIP",
                            style: TextStyle(
                              letterSpacing: 1.5, 
                              fontWeight: FontWeight.w900, 
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 4. Enhanced Control Bar (Next / Get Started)
          _buildBottomControlBar(currentAccent),
        ],
      ),
    );
  }

  Widget _buildDynamicBackground(Color accent) {
    return AnimatedBuilder(
      animation: _shinyController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: -100 + (20 * _shinyController.value),
              right: -50,
              child: _blurCircle(450, accent.withOpacity(0.08)),
            ),
            Positioned(
              bottom: 100 - (30 * _shinyController.value),
              left: -80,
              child: _blurCircle(400, accent.withOpacity(0.12)),
            ),
          ],
        );
      },
    );
  }

  Widget _blurCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }

  Widget _buildPage({
    required String title,
    required String subtitle,
    required String desc,
    required String assetPath,
    required Color accent,
  }) {
    return Column(
      children: [
        const Spacer(flex: 2),
        Stack(
          alignment: Alignment.center,
          children: [
            AnimatedBuilder(
              animation: _shinyController,
              builder: (context, child) {
                return Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accent.withOpacity(0.2),
                        accent.withOpacity(0.03),
                      ],
                    ),
                  ),
                );
              },
            ),
            RotationTransition(
              turns: _shinyController,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: accent.withOpacity(0.15),
                    width: 1.5,
                  ),
                ),
              ),
            ),
            Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent.withOpacity(0.22),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.12),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                assetPath,
                width: 210,
                height: 210,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (_, __, ___) => ColoredBox(
                  color: Colors.white,
                  child: Icon(
                    Icons.eco_rounded,
                    size: 88,
                    color: accent,
                  ),
                ),
              ),
            ),
          ],
        ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 12),
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [const Color(0xFF0A0E0C), accent.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(bounds),
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 46,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                    letterSpacing: -1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                desc,
                style: TextStyle(
                  color: Colors.black.withOpacity(0.5),
                  fontSize: 16,
                  height: 1.6,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        const Spacer(flex: 3),
      ],
    );
  }

  Widget _buildBottomControlBar(Color accent) {
    bool isLastPage = _currentPage == _onboardingData.length - 1;

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Page Indicators
              Row(
                children: List.generate(
                  _onboardingData.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 500),
                    margin: const EdgeInsets.only(right: 6),
                    height: 6,
                    width: _currentPage == index ? 32 : 6,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? accent : const Color(0xFFE8E8E8),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              // Action Button (Next or Get Started)
              GestureDetector(
                onTap: () {
                  if (!isLastPage) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOutQuart,
                    );
                  } else {
                    _navigateToHome(); // Linked to Home
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 15),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isLastPage ? "GET STARTED" : "NEXT",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}