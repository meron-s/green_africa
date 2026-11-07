import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'profile_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/login_screen.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/signup_screen.dart';

class AuthGatekeeperScreen extends ConsumerWidget {
  const AuthGatekeeperScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(authProvider);

    return authAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Colors.green)),
      ),
      error: (_, __) => const ProfileScreen(),
      data: (user) => user != null ? const ProfileScreen() : const _GuestProfileView(),
    );
  }
}

class _GuestProfileView extends StatelessWidget {
  const _GuestProfileView();

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF2D7D46);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          l10n.harvestProfile,
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25.0),
        child: Column(
          children: [
            const SizedBox(height: 50),
            Center(
              child: Container(
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D7D46).withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_outline_rounded, size: 70, color: primaryGreen),
              ),
            ),
            const SizedBox(height: 40),
            Center(
              child: Text(
                l10n.welcomeToGreenAfrica,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.signInToAccess,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 45),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  elevation: 0,
                ),
                child: Text(
                  l10n.signIn.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.1),
                ),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignupScreen()),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: primaryGreen, width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  l10n.createAccount.toUpperCase(),
                  style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: primaryGreen, letterSpacing: 1.1),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Divider(color: Colors.grey.shade300)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    l10n.orSellWithUs,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ),
                Expanded(child: Divider(color: Colors.grey.shade300)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LoginScreen(initialIsMerchant: true),
                  ),
                ),
                icon: const Icon(Icons.storefront_rounded, color: AppColors.primaryGreen, size: 22),
                label: Text(
                  l10n.merchantPortalBtn,
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryGreen,
                    fontSize: 14.5,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFECFDF5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Color(0xFFA7F3D0)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 80),
            Text('Green Africa Farm v1.0.0', style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade400, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
