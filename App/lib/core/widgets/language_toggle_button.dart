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

/// Opens a simplified modal bottom sheet to select language
void showLanguageSelectorSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 540),
    builder: (context) => const _LanguageSelectorSheetContent(),
  );
}

class _LanguageSelectorSheetContent extends ConsumerWidget {
  const _LanguageSelectorSheetContent();

  static const Color forestGreen = Color(0xFF176B3A);
  static const Color softNaturalGreen = Color(0xFFF1F7F1);
  static const Color subtleGreenBorder = Color(0xFFE2EBE3);
  static const Color darkTextColor = Color(0xFF202B25);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: subtleGreenBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title Row: "Select Language"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Language',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: darkTextColor,
                      letterSpacing: -0.2,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: Color(0xFF718079),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: subtleGreenBorder),
              const SizedBox(height: 6),

              // Four simple language rows: English, አማርኛ, Afaan Oromoo, Af-Soomaali
              ...List.generate(appSupportedLanguages.length, (index) {
                final lang = appSupportedLanguages[index];
                final isSelected = currentLocale.languageCode == lang.code;
                final isLast = index == appSupportedLanguages.length - 1;

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () async {
                          HapticFeedback.selectionClick();
                          await ref
                              .read(localeProvider.notifier)
                              .setLocale(Locale(lang.code));
                        },
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? softNaturalGreen
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                lang.nativeName,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? forestGreen
                                      : darkTextColor,
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_rounded,
                                  color: forestGreen,
                                  size: 20,
                                )
                              else
                                const SizedBox(width: 20, height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!isLast)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: subtleGreenBorder,
                        indent: 8,
                        endIndent: 8,
                      ),
                  ],
                );
              }),

              const SizedBox(height: 18),

              // Simple Green "Done" Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: forestGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Done',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }
}
