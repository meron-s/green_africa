import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/providers/locale_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class LanguageModel {
  final String code;
  final String nativeName;
  final String englishName;
  final String shortCode;
  final String subtitle;

  const LanguageModel({
    required this.code,
    required this.nativeName,
    required this.englishName,
    required this.shortCode,
    required this.subtitle,
  });
}

const List<LanguageModel> appSupportedLanguages = [
  LanguageModel(
    code: 'en',
    nativeName: 'English',
    englishName: 'English',
    shortCode: 'EN',
    subtitle: 'Marketplace standard',
  ),
  LanguageModel(
    code: 'am',
    nativeName: 'አማርኛ',
    englishName: 'Amharic',
    shortCode: 'አማ',
    subtitle: 'የኢትዮጵያ የሥራ ቋንቋ',
  ),
  LanguageModel(
    code: 'om',
    nativeName: 'Afaan Oromoo',
    englishName: 'Oromo',
    shortCode: 'ORO',
    subtitle: 'Afaan Mootummaa Naannoo',
  ),
  LanguageModel(
    code: 'so',
    nativeName: 'Af-Soomaali',
    englishName: 'Somali',
    shortCode: 'SOM',
    subtitle: 'Afka Gobolka Soomaalida',
  ),
];

class LanguageToggleButton extends ConsumerWidget {
  final bool isDark;
  final bool compact;

  const LanguageToggleButton({
    super.key,
    this.isDark = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final activeLang = appSupportedLanguages.firstWhere(
      (lang) => lang.code == currentLocale.languageCode,
      orElse: () => appSupportedLanguages.first,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          showLanguageSelectorSheet(context);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: compact ? 4 : 6,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.18)
                : const Color(0xFFE8F5E9).withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.3)
                  : Colors.green.shade300.withValues(alpha: 0.5),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.12)
                    : Colors.green.shade200.withValues(alpha: 0.25),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.translate_rounded,
                size: compact ? 13 : 15,
                color: isDark ? Colors.white : Colors.green.shade800,
              ),
              const SizedBox(width: 5),
              Text(
                activeLang.shortCode,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                  color: isDark ? Colors.white : Colors.green.shade900,
                ),
              ),
              const SizedBox(width: 3),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: compact ? 14 : 16,
                color: isDark ? Colors.white70 : Colors.green.shade800,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a beautiful modal bottom sheet to select language
void showLanguageSelectorSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => const _LanguageSelectorSheetContent(),
  );
}

class _LanguageSelectorSheetContent extends ConsumerWidget {
  const _LanguageSelectorSheetContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context);
    final primaryColor = Colors.green.shade700;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Header Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.language_rounded,
                    color: primaryColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.selectLanguage ?? 'Select Language',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Colors.grey.shade900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ቋንቋ ይምረጡ • Filadhu • Dooro Luqadda',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close_rounded,
                    color: Colors.grey.shade600,
                    size: 22,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            const Divider(height: 1, color: Color(0xFFEEEEEE)),
            const SizedBox(height: 14),

            // Language Options
            ...appSupportedLanguages.map((lang) {
              final isSelected = currentLocale.languageCode == lang.code;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () async {
                      HapticFeedback.selectionClick();
                      await ref
                          .read(localeProvider.notifier)
                          .setLocale(Locale(lang.code));
                      if (context.mounted) {
                        Navigator.pop(context);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.green.shade50.withValues(alpha: 0.8)
                            : Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected
                              ? primaryColor
                              : Colors.grey.shade200,
                          width: isSelected ? 1.8 : 1.0,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Colors.green.withValues(alpha: 0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryColor.withValues(alpha: 0.12)
                                  : Colors.grey.shade100,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? primaryColor.withValues(alpha: 0.3)
                                    : Colors.grey.shade200,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              lang.shortCode,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: isSelected
                                    ? primaryColor
                                    : Colors.grey.shade800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      lang.nativeName,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: isSelected
                                            ? Colors.green.shade900
                                            : Colors.grey.shade900,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '(${lang.englishName})',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  lang.subtitle,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    color: isSelected
                                        ? Colors.green.shade700
                                        : Colors.grey.shade500,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? primaryColor
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? primaryColor
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                            ),
                            child: isSelected
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
