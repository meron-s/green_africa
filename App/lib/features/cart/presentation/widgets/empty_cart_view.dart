import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../auth/presentation/screens/login_screen.dart';

class EmptyCartView extends ConsumerWidget {
  const EmptyCartView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Matching your food-themed green
    final Color primaryGreen = const Color(0xFF2D7D46);
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Outlined Cart Icon
            Icon(
              Icons.shopping_cart_outlined, 
              size: 120, 
              color: Colors.grey.shade300
            ),
            const SizedBox(height: 30),
            
            Text(
              l10n.signInToOrder,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 22, 
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            
            Text(
              l10n.signInToAccess,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                color: Colors.grey.shade500,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 40),
            
            // SIGN IN Button -> Navigates to LoginScreen
            SizedBox(
              width: 200,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15), // Matching your Login UI
                  ),
                ),
                child: Text(
                  l10n.signIn.toUpperCase(), 
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.bold, 
                    color: Colors.white,
                    fontSize: 16,
                  )
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Continue Shopping -> Goes back to Home Tab
            TextButton(
              onPressed: () {
                ref.read(bottomNavIndexProvider.notifier).set(2);
              },
              child: Text(
                l10n.continueShopping,
                style: GoogleFonts.plusJakartaSans(
                  color: primaryGreen, 
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}