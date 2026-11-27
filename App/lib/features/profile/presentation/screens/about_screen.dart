import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/widgets/app_brand_logo.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final Color primaryGreen = const Color(0xFF2D7D46);

  static const String _termsOfService = '''
Last Updated: March 2026

1. ACCEPTANCE OF TERMS
By downloading, installing, or using the Green Africa Farm mobile application ("App"), you agree to be bound by these Terms of Service. If you do not agree, please do not use the App.

2. DESCRIPTION OF SERVICE
Green Africa Farm is a digital marketplace that connects Ethiopian farmers and agricultural producers directly with consumers. We facilitate the purchase and delivery of fresh, organic farm produce and agricultural inputs.

3. USER ACCOUNTS
You must register an account to place orders. You are responsible for maintaining the confidentiality of your account credentials. You must provide accurate and complete information during registration. You must be at least 18 years old to create an account.

4. ORDERS AND PAYMENTS
All orders are subject to product availability. Prices are listed in Ethiopian Birr (ETB). Payments are processed securely through Chapa payment gateway. Once an order is confirmed and payment is initiated, cancellations may not be possible.

5. DELIVERY
Delivery times are estimates and may vary based on location and availability. Green Africa Farm is not responsible for delays caused by circumstances beyond our control. Delivery fees, if applicable, will be displayed at checkout.

6. PRODUCT QUALITY
We work directly with verified local farmers to ensure product quality. If you receive a damaged or incorrect product, please contact us within 24 hours of delivery.

7. PROHIBITED CONDUCT
You may not use the App for any unlawful purpose. You may not attempt to gain unauthorized access to any part of the App. You may not post false, misleading, or fraudulent information.

8. INTELLECTUAL PROPERTY
All content in the App, including logos, text, and images, is the property of Green Africa Farm and is protected by applicable intellectual property laws.

9. LIMITATION OF LIABILITY
Green Africa Farm shall not be liable for any indirect, incidental, or consequential damages arising from your use of the App.

10. CHANGES TO TERMS
We reserve the right to modify these Terms at any time. Continued use of the App after changes constitutes acceptance of the new Terms.

11. CONTACT
For questions about these Terms, contact us at legal@greenafricafarm.com
''';

  static const String _privacyPolicy = '''
Last Updated: March 2026

1. INTRODUCTION
Green Africa Farm ("we", "our", "us") is committed to protecting your personal information. This Privacy Policy explains how we collect, use, and safeguard your data.

2. INFORMATION WE COLLECT
Personal Information: Name, email address, phone number, and delivery address provided during registration and checkout.
Usage Data: Information about how you use the App, including pages visited and products viewed.
Device Information: Device type, operating system, and unique device identifiers.
Location Data: Only when you grant permission, to improve delivery accuracy.

3. HOW WE USE YOUR INFORMATION
To process and fulfill your orders.
To send order confirmations and delivery updates.
To improve our App and services.
To communicate promotions and new products (you may opt out at any time).
To comply with legal obligations.

4. DATA SHARING
We do not sell your personal information to third parties. We share data only with:
Delivery partners, to fulfill your orders.
Payment processors (Chapa), to process transactions securely.
Service providers who assist in operating our App, under strict confidentiality agreements.

5. DATA SECURITY
We implement industry-standard security measures including encryption and secure servers to protect your data. However, no method of transmission over the internet is 100% secure.

6. DATA RETENTION
We retain your personal data for as long as your account is active or as needed to provide services. You may request deletion of your account and associated data at any time.

7. YOUR RIGHTS
You have the right to access, correct, or delete your personal information. To exercise these rights, contact us at privacy@greenafricafarm.com.

8. COOKIES
The App may use cookies and similar tracking technologies to enhance your experience. You can control cookie settings through your device settings.

9. CHILDREN'S PRIVACY
Our App is not intended for children under 13. We do not knowingly collect personal information from children.

10. CHANGES TO THIS POLICY
We may update this Privacy Policy periodically. We will notify you of significant changes through the App or via email.

11. CONTACT US
For privacy-related questions or concerns:
Email: privacy@greenafricafarm.com
Address: Addis Ababa, Ethiopia
''';

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $urlString');
    }
  }

  // Dynamic legal content viewer
  void _showLegalContent(String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 20),
            Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            Expanded(
              child: SingleChildScrollView(
                child: Text(content, style: GoogleFonts.plusJakartaSans(height: 1.6, color: Colors.grey.shade800)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: Text(l10n?.aboutTitle ?? "About", style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 30),
            // Updated to Asset Image
            Center(
              child: SizedBox(
                width: 96,
                height: 96,
                child: AppBrandLogo.image(fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 15),
            Text(l10n?.appName ?? "Green Africa Farm", style: GoogleFonts.plusJakartaSans(fontSize: 24, fontWeight: FontWeight.bold)),
            Text(l10n?.version ?? "Version 1.0.0", style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 30),

            _buildSectionHeader(l10n?.aboutUs ?? "About Us"),
            _buildInfoCard(
              "Your Complete Farm Source – Crops & Livestock, One App\n\nWelcome to Green Africa Farm. We are the premier e-commerce platform built for modern farmers and agriculture enthusiasts. With Green Africa Farm, every input and produce your farm needs is just a tap away.",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.theProblemWeSaw ?? "The Problem We Saw"),
            _buildInfoCard(
              "For too long, agricultural supply chains have been divided. Crop farmers buy from agro-dealers. Livestock keepers travel to animal health stores. If you do both, you waste precious time, fuel, and money moving between different suppliers.\n\nGreen Africa Farm was born to fix that.",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.ourMission ?? "Our Mission"),
            _buildInfoCard(
              "To become the most trusted, one-stop digital source for verified agricultural and livestock production inputs across Africa. We empower farmers to save time, reduce costs, and increase yields – whether from the soil or the animal pen.",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.whatWeOffer ?? "What We Offer Under One Digital Roof"),
            _buildInfoCard(
              "🌱 Crop Production Inputs\n\n· Certified seeds (maize, rice, vegetables, legumes)\n· Liquid and granular fertilizers (NPK, Urea, organic)\n· Crop protection: herbicides, insecticides, fungicides\n· Soil amendments and growth stimulants\n· Irrigation accessories and shade nets\n\n🐄 Livestock Production Inputs\n\n· Quality animal feed (dairy meal, layers mash, broiler starter, pig grower)\n· Veterinary medicines, vaccines, and dewormers\n· Livestock health supplements and minerals\n· Day-old chicks, weaner pigs, and goat kids (from verified hatcheries)\n· Animal health equipment (syringes, drench guns, hoof trimmers)\n· Dairy hygiene (teat dips, udder washes, milking filters)",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.whyFarmersChoose ?? "Why Farmers Choose Green Africa Farm"),
            _buildInfoCard(
              "1. Verified Quality, Zero Compromise\nEvery product on Green Africa Farm comes from licensed manufacturers or authorized distributors. We batch-test crop chemicals and check feed expiration dates before dispatch. No fakes. No expired goods.\n\n2. Smart Logistics for Both Farm Types\n\n· Crop inputs ship in moisture-proof packaging.\n· Livestock biologics (vaccines, semen) travel in our cold-chain vehicles.\n· Bulk feed and fertilizer come via flatbed trucks.\n· You can split one order: crop inputs delivered Monday, livestock feed Wednesday – at no extra coordination cost.\n\n3. Expert Support, Not Just a Cart\nOur in-app helpline connects you to agronomists (for crop questions) and animal health technicians (for livestock issues). If you are unsure which pesticide kills a new pest or which vaccine schedule your goats need – just ask.\n\n4. Built for Low-Connectivity Areas\n\n· Works offline – add to cart without internet.\n· USSD fallback option for basic ordering.\n· Voice notes in local languages to describe what you need.\n\n5. Farmer Rewards Program\nEvery purchase earns FarmCoins. Redeem them for discounts on your next bag of feed, packet of seeds, or even free veterinary consultation.",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.whoIsItFor ?? "Who Is Green Africa Farm For?"),
            _buildInfoCard(
              "· Mixed crop-livestock farmers: The backbone of food production.\n· Dairy and poultry farmers: Who need consistent, high-quality feed and animal health products.\n· Vegetable and cereal growers: Requiring timely seeds, fertilizers, and crop protection.\n· Agri-retailers and cooperatives: Wanting bulk ordering and scheduled deliveries for their members.\n· New farmers: Starting both a garden and a small goat or chicken project.",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.ourCoreValues ?? "Our Core Values"),
            _buildValueCard(
              icon: Icons.check_circle_rounded,
              title: l10n?.honestyTitle ?? "Honesty",
              description: l10n?.honestyDesc ?? "Every product label, expiry date, and price is transparent.",
            ),
            _buildValueCard(
              icon: Icons.thumb_up_rounded,
              title: l10n?.reliabilityTitle ?? "Reliability",
              description: l10n?.reliabilityDesc ?? "If we say \"delivery by Thursday,\" we deliver by Thursday.",
            ),
            _buildValueCard(
              icon: Icons.group_rounded,
              title: l10n?.inclusivityTitle ?? "Inclusivity",
              description: l10n?.inclusivityDesc ?? "We serve the one-acre farmer and the hundred-acre farmer equally.",
            ),
            _buildValueCard(
              icon: Icons.lightbulb_rounded,
              title: l10n?.innovationTitle ?? "Innovation",
              description: l10n?.innovationDesc ?? "We constantly add features like planting calendars and livestock health reminders.",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.ourPromise ?? "Our Promise to You"),
            _buildInfoCard(
              "Green Africa Farm is not just a marketplace. We are your partner in productivity. When your crops thrive and your animals flourish, we succeed too. That is why we stand behind every product sold on our platform.\n\n> Yonas:\n· Easy returns: Damaged or incorrect input? We replace it free.\n· Transparent pricing: No hidden delivery fees. See total cost before checkout.\n· Farmer education: Free articles, videos, and live Q&A sessions on crop and livestock management.",
            ),

            const SizedBox(height: 20),
            _buildSectionHeader(l10n?.joinMovement ?? "Join the Green Africa Farm Movement"),
            _buildInfoCard(
              "Stop running from shop to shop. Stop worrying about fake inputs. Stop paying separate delivery fees for crop and animal supplies.\n\nDownload Green Africa Farm today – available on Google Play and the App Store.\n\nOne farm. One app. Endless possibilities.\n\n\"From seed to feed, from sprout to snout – Green Africa Farm has your farm covered.\"\n\nSincerely,\n\nThe Green Africa Farm Team\nFarmers, agronomists, veterinarians, and technologists – united for your success.",
            ),

            const SizedBox(height: 30),
            _buildSectionHeader(l10n?.followUs ?? "Follow Us"),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildSocialIcon(Icons.music_note_rounded, "https://tiktok.com/@greenafrica"), // TikTok
                  const SizedBox(width: 20),
                  _buildSocialIcon(Icons.facebook_rounded, "https://facebook.com/greenafrica"),
                ],
              ),
            ),

            _buildSectionHeader(l10n?.legal ?? "Legal"),
            _buildListCard([
              _buildListTile(
                Icons.description_outlined,
                l10n?.termsOfService ?? 'Terms of Service',
                null,
                showArrow: true,
                onTap: () => _showLegalContent(l10n?.termsOfService ?? 'Terms of Service', _termsOfService),
              ),
              _buildListTile(
                Icons.privacy_tip_outlined,
                l10n?.privacyPolicy ?? 'Privacy Policy',
                null,
                showArrow: true,
                onTap: () => _showLegalContent(l10n?.privacyPolicy ?? 'Privacy Policy', _privacyPolicy),
              ),
            ]),

            const SizedBox(height: 40),
            Text(l10n?.allRightsReserved ?? "© 2026 Green Africa Farm. All rights reserved.", style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 12)),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildInfoCard(String text) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10)]),
      child: Text(text, style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade700, height: 1.6, fontSize: 14)),
    );
  }

  Widget _buildListCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildListTile(IconData icon, String title, String? subtitle, {bool showArrow = false, VoidCallback? onTap}) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: primaryGreen.withValues(alpha: 0.05), shape: BoxShape.circle),
          child: Icon(icon, color: primaryGreen, size: 20),
        ),
        title: Text(title, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
        subtitle: subtitle != null ? Text(subtitle, style: GoogleFonts.plusJakartaSans(fontSize: 13, color: Colors.grey.shade600)) : null,
        trailing: showArrow ? const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey) : null,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon, String url) {
    return InkWell(
      onTap: () => _launchURL(url),
      borderRadius: BorderRadius.circular(50),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: primaryGreen,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: primaryGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildValueCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: primaryGreen.withOpacity(0.1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: primaryGreen,
              size: 22,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                    height: 1.5,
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