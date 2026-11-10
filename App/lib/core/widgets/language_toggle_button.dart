import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/providers/locale_provider.dart';

class LanguageModel {
  final String code;
  final String nativeName;
  final String englishName;
  final String shortCode;
  final String countryCode;
  final String displayName;
  final String subtitle;

  const LanguageModel({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.shortCode,
    required this.countryCode,
    required this.displayName,
    required this.subtitle,
  });
}

const List<LanguageModel> appSupportedLanguages = [
  LanguageModel(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
    shortCode: 'EN',
    countryCode: 'GB',
    displayName: 'English (EN)',
    subtitle: 'Marketplace standard',
  ),
  LanguageModel(
    code: 'am',
    nativeName: 'አማርኛ',
    englishName: 'Amharic',
    shortCode: 'AM',
    countryCode: 'ET',
    displayName: 'አማርኛ (AM)',
    subtitle: 'የኢትዮጵያ የሥራ ቋንቋ',
  ),
  LanguageModel(
    code: 'om',
    nativeName: 'Afaan Oromoo',
    englishName: 'Oromo',
    shortCode: 'OM',
    countryCode: 'ET',
    displayName: 'Afaan Oromoo (OM)',
    subtitle: 'Afaan Mootummaa Naannoo',
  ),
  LanguageModel(
    code: 'so',
    nativeName: 'Af-Soomaali',
    englishName: 'Somali',
    shortCode: 'SO',
    countryCode: 'ET',
    displayName: 'Af-Soomaali (SO)',
    subtitle: 'Afka Gobolka Soomaalida',
  ),
];

class LanguageToggleButton extends ConsumerStatefulWidget {
  final bool isDark;
  final bool compact;

  const LanguageToggleButton({
    super.key,
    this.isDark = false,
    this.compact = false,
  });

  @override
  ConsumerState<LanguageToggleButton> createState() => _LanguageToggleButtonState();
}

class _LanguageToggleButtonState extends ConsumerState<LanguageToggleButton> {
  final GlobalKey _buttonKey = GlobalKey();
  bool _isOpen = false;

  Future<void> _showLanguageDropdown(BuildContext context) async {
    HapticFeedback.lightImpact();
    final renderBox = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    final offset = renderBox?.localToGlobal(Offset.zero) ?? Offset.zero;
    final size = renderBox?.size ?? Size.zero;

    setState(() => _isOpen = true);

    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'LanguageMenu',
      barrierColor: Colors.black.withValues(alpha: 0.12),
      transitionDuration: const Duration(milliseconds: 160),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        final screenWidth = MediaQuery.of(dialogContext).size.width;
        const menuWidth = 220.0;
        final rightPosition = (screenWidth - (offset.dx + size.width)).clamp(12.0, screenWidth - menuWidth - 12);
        final topPosition = offset.dy + size.height + 6;

        return Stack(
          children: [
            Positioned(
              top: topPosition,
              right: rightPosition,
              child: Material(
                color: Colors.transparent,
                child: _LanguageDropdownCard(
                  onSelected: () {
                    Navigator.of(dialogContext).pop();
                  },
                ),
              ),
            ),
          ],
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            alignment: Alignment.topRight,
            child: child,
          ),
        );
      },
    );

    if (mounted) {
      setState(() => _isOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = ref.watch(localeProvider);
    final activeLang = appSupportedLanguages.firstWhere(
      (lang) => lang.code == currentLocale.languageCode,
      orElse: () => appSupportedLanguages.first,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        key: _buttonKey,
        onTap: () => _showLanguageDropdown(context),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: widget.compact ? 8 : 10,
            vertical: widget.compact ? 4 : 5.5,
          ),
          decoration: BoxDecoration(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.18)
                : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.isDark
                  ? Colors.white.withValues(alpha: 0.3)
                  : const Color(0xFFE2EBE3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.language_rounded,
                size: widget.compact ? 14 : 15,
                color: widget.isDark ? Colors.white : const Color(0xFF176B3A),
              ),
              const SizedBox(width: 4),
              Text(
                activeLang.shortCode,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: widget.compact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w700,
                  color: widget.isDark ? Colors.white : const Color(0xFF176B3A),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                _isOpen
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: widget.compact ? 15 : 16,
                color: widget.isDark ? Colors.white70 : const Color(0xFF176B3A),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dropdown menu card styled to match reference design
class _LanguageDropdownCard extends ConsumerWidget {
  final VoidCallback onSelected;

  const _LanguageDropdownCard({required this.onSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);

    return Container(
      width: 224,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: SELECT LANGUAGE
          Text(
            'SELECT LANGUAGE',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF8A99AD),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 10),

          // Language options
          ...appSupportedLanguages.map((lang) {
            final isSelected = currentLocale.languageCode == lang.code;

            return InkWell(
              onTap: () async {
                HapticFeedback.selectionClick();
                await ref.read(localeProvider.notifier).setLocale(Locale(lang.code));
                onSelected();
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.5, horizontal: 2.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 26,
                      child: Text(
                        lang.countryCode,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF111827),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        lang.displayName,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: Color(0xFF111827),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Fallback modal sheet for selecting language
void showLanguageSelectorSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: _LanguageDropdownCard(
            onSelected: () => Navigator.pop(context),
          ),
        ),
      ),
    ),
  );
}
