import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

const String kMarketplaceProfileAvatarUrl =
    'https://img.icons8.com/liquid-glass-color/1200/user-male-circle.jpg';

class MarketplaceProfileMenuButton extends ConsumerWidget {
  const MarketplaceProfileMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return auth.when(
      loading: () => _AvatarRing(child: _avatarImage(null)),
      error: (_, __) => _AvatarRing(
        onTap: () => _openProfileTab(ref),
        child: _avatarImage(null),
      ),
      data: (user) {
        if (user == null) {
          return _AvatarRing(
            onTap: () => _openProfileTab(ref),
            child: _avatarImage(null),
          );
        }

        return PopupMenuButton<String>(
          offset: const Offset(0, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: Colors.white,
          elevation: 8,
          onSelected: (value) async {
            if (value == 'profile') {
              _openProfileTab(ref);
            } else if (value == 'logout') {
              await ref.read(authProvider.notifier).logout();
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem<String>(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${user.firstname} ${user.lastname}'.trim(),
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: const Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                  if (user.mobile.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      user.mobile,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        color: const Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const PopupMenuDivider(),
            PopupMenuItem(
              value: 'profile',
              child: Text(
                AppLocalizations.of(context)?.profile ?? 'Profile',
                style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
              ),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Text(
                AppLocalizations.of(context)?.logout ?? 'Log out',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
          child: _AvatarRing(
            child: _avatarImage(user.firstname),
          ),
        );
      },
    );
  }

  void _openProfileTab(WidgetRef ref) {
    HapticFeedback.lightImpact();
    ref.read(bottomNavIndexProvider.notifier).set(4);
  }

  Widget _avatarImage(String? initialsSource) {
    return ClipOval(
      child: ImageHelper.buildNetworkImage(
        imageUrl: kMarketplaceProfileAvatarUrl,
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        errorWidget: CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.emerald50,
          child: Text(
            (initialsSource != null && initialsSource.trim().isNotEmpty)
                ? initialsSource.trim()[0].toUpperCase()
                : '?',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w800,
              color: AppColors.primaryGreen,
            ),
          ),
        ),
      ),
    );
  }
}

class _AvatarRing extends StatelessWidget {
  const _AvatarRing({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 40,
          height: 40,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFE5E7EB),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
