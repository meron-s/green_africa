import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/core/widgets/app_brand_logo.dart';
import 'package:ecommerce_app_1/core/widgets/language_toggle_button.dart';
import 'package:ecommerce_app_1/core/widgets/merchant_profile_menu_button.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/pages/home_page.dart';
import 'package:ecommerce_app_1/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:ecommerce_app_1/features/profile/presentation/screens/change_pin_screen.dart';
import 'merchant_stores_screen.dart';
import 'merchant_verify_doc_screen.dart';
import 'merchant_packages_screen.dart';
import 'merchant_reports_screen.dart';
import 'merchant_rejected_products_screen.dart';

class MerchantProfileScreen extends ConsumerStatefulWidget {
  const MerchantProfileScreen({super.key});

  @override
  ConsumerState<MerchantProfileScreen> createState() => _MerchantProfileScreenState();
}

class _MerchantProfileScreenState extends ConsumerState<MerchantProfileScreen> {
  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sign Out?', style: GoogleFonts.fraunces(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to sign out of your merchant portal?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await ref.read(authProvider.notifier).logout();
      await TokenService.clear();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomePage()),
          (_) => false,
        );
      }
    }
  }

  Future<void> _openEditProfile() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const EditProfileScreen()),
    );
    if (updated == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      body: FutureBuilder<Map<String, String>?>(
        future: TokenService.getSavedUserData(),
        builder: (context, snapshot) {
          final user = snapshot.data;
          final name = '${user?['firstname'] ?? ''} ${user?['lastname'] ?? ''}'.trim();
          final email = user?['email'] ?? 'merchant@greenafricafarm.com';
          final mobile = user?['mobile'] ?? 'N/A';
          final storeName = user?['storeName']?.isNotEmpty == true
              ? user!['storeName']
              : '${user?['firstname'] ?? 'Merchant'}\'s Farm Hub';

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF091F14), Color(0xFF1B4332)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Spacer(),
                            const LanguageToggleButton(
                              compact: true,
                              isDark: true,
                            ),
                            const SizedBox(width: 8),
                            const MerchantProfileMenuButton(isDark: true),
                          ],
                        ),
                        const SizedBox(height: 8),
                        const AppBrandLogoCircle(),
                        const SizedBox(height: 14),
                        Text(
                          storeName ?? 'My Farm',
                          style: GoogleFonts.fraunces(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          name.isNotEmpty ? name : 'Merchant Account',
                          style: GoogleFonts.inter(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.accentGreen),
                          ),
                          child: const Text(
                            'VERIFIED PRODUCER / MERCHANT',
                            style: TextStyle(
                              color: AppColors.emerald200,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Contact Info Card with Edit Profile button
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Profile & Contact Info',
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                                InkWell(
                                  onTap: _openEditProfile,
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryGreen.withValues(alpha: 0.08),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: AppColors.primaryGreen.withValues(alpha: 0.2)),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.edit_outlined, size: 14, color: AppColors.primaryGreen),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Edit Profile',
                                          style: GoogleFonts.inter(
                                            color: AppColors.primaryGreen,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 20),
                            _buildInfoTile(Icons.person_outline_rounded, 'Full Name', name.isNotEmpty ? name : 'N/A'),
                            const Divider(height: 16),
                            _buildInfoTile(Icons.email_outlined, 'Email', email),
                            const Divider(height: 16),
                            _buildInfoTile(Icons.phone_outlined, 'Phone', mobile),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      Text(
                        'Business & Compliance',
                        style: GoogleFonts.fraunces(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF181712),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
                        ),
                        child: Column(
                          children: [
                            _buildActionTile(
                              icon: Icons.lock_reset_rounded,
                              iconColor: AppColors.primaryGreen,
                              title: 'Security PIN & Password',
                              subtitle: 'Change or reset your login PIN with Brevo OTP',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const ChangePinScreen()),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            _buildActionTile(
                              icon: Icons.store_rounded,
                              iconColor: AppColors.primaryGreen,
                              title: 'Manage Stores & Hubs',
                              subtitle: 'Add branches, update farm locations',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MerchantStoresScreen()),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            _buildActionTile(
                              icon: Icons.verified_user_rounded,
                              iconColor: const Color(0xFFD97706),
                              title: 'Document Verification',
                              subtitle: 'TIN, trade license & Kebele ID upload',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MerchantVerifyDocScreen()),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            _buildActionTile(
                              icon: Icons.workspace_premium_rounded,
                              iconColor: const Color(0xFF7C3AED),
                              title: 'Membership Tier',
                              subtitle: '100% Free • All features unlocked',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MerchantPackagesScreen()),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            _buildActionTile(
                              icon: Icons.report_problem_outlined,
                              iconColor: Colors.redAccent,
                              title: 'Rejected Listings Audit',
                              subtitle: 'View items needing compliance fix',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MerchantRejectedProductsScreen()),
                                );
                              },
                            ),
                            const Divider(height: 1),
                            _buildActionTile(
                              icon: Icons.help_outline_rounded,
                              iconColor: AppColors.primaryGreen,
                              title: 'Support Tickets',
                              subtitle: 'Report issue or message admin desk',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const MerchantReportsScreen()),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Sign Out Button
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(18),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626), size: 20),
                            ),
                            title: Text(
                              'Sign Out of Merchant Portal',
                              style: GoogleFonts.inter(
                                color: const Color(0xFFDC2626),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right, color: Color(0xFFDC2626)),
                            onTap: () => _logout(context),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.grey.shade400, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 11, color: Colors.grey.shade500)),
            Text(value, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF181712))),
          ],
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        title: Text(title, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(subtitle, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade500)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
