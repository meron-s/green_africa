import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/auth/presentation/screens/login_screen.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import '../widgets/profile_menu_tile.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/chat_gatekeeper_screen.dart';
import 'about_screen.dart';
import 'language_screen.dart';
import 'edit_profile_screen.dart';
import 'change_pin_screen.dart';

import 'package:ecommerce_app_1/features/merchant/presentation/screens/merchant_shell_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.value;
    const primaryGreen = AppColors.emerald700;

    final String displayName = user?.fullName ?? 'Green Africa Farm User';
    final String displayEmail = user?.email ?? '';
    final String displayRole = user?.role ?? 'user';
    final bool isMerchantUser = displayRole.toLowerCase() == 'merchant';
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        title: Text(l10n.harvestProfile, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: AppColors.slate900)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh profile data
          ref.invalidate(authProvider);
        },
        color: AppColors.primaryGreen,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 20),
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              _buildUserHeader(context, displayName, displayEmail, displayRole, primaryGreen),
              const SizedBox(height: 35),

              // MERCHANT SWITCH / PORTAL TILE
              ProfileMenuTile(
                icon: Icons.storefront_rounded,
                title: isMerchantUser ? l10n.merchantDashboard : l10n.becomeMerchant,
                trailingText: isMerchantUser ? 'Portal' : l10n.exploreMore,
                onTap: () {
                  if (isMerchantUser) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MerchantShellScreen()),
                    );
                  } else {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(initialIsMerchant: true),
                      ),
                    );
                  }
                },
              ),
              const Divider(height: 1),

              ProfileMenuTile(
                icon: Icons.person_outline_rounded,
                title: l10n.editProfileInfo,
                trailingText: 'Personal',
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                  );
                  ref.invalidate(authProvider);
                },
              ),
              const Divider(height: 1),

              ProfileMenuTile(
                icon: Icons.lock_reset_rounded,
                title: l10n.changeSecurityPin,
                trailingText: 'Security',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChangePinScreen()),
                ),
              ),
              const Divider(height: 1),

              ProfileMenuTile(
                icon: Icons.forum_outlined,
                title: l10n.merchantCustomerChats,
                trailingText: 'Direct',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatGatekeeperScreen()),
                ),
              ),
              const Divider(height: 1),
              ProfileMenuTile(
                icon: Icons.language_outlined,
                title: l10n.appLanguage,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageScreen())),
              ),
              const Divider(height: 1),
              ProfileMenuTile(
                icon: Icons.eco_outlined,
                title: AppLocalizations.of(context)!.aboutGreenAfrica,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: () => _showLogoutDialog(context, ref),
                  icon: const Icon(Icons.power_settings_new_rounded, color: Colors.white),
                  label: Text('LOGOUT', style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emerald800,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Text(
                'Version 1.0.0 (Stable)',
                style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade400, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.power_settings_new_rounded, color: Colors.red.shade400, size: 40),
            ),
            const SizedBox(height: 16),
            Text(l10n.signOutTitle, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.black87)),
            const SizedBox(height: 10),
            Text(
              l10n.signOutConfirm,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade600, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(l10n.cancel, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context);
                      await ref.read(authProvider.notifier).logout();
                      await TokenService.clear();
                      if (context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                          (_) => false,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade400,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(l10n.signOut, style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserHeader(
    BuildContext context,
    String name,
    String email,
    String role,
    Color primaryGreen,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryGreen.withOpacity(0.04),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: primaryGreen.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: primaryGreen, width: 2),
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: Colors.white,
              child: Icon(Icons.person_rounded, color: primaryGreen, size: 35),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  email.isNotEmpty ? email : role,
                  style: GoogleFonts.plusJakartaSans(
                    color: primaryGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Icon(Icons.edit_square, color: primaryGreen, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}
