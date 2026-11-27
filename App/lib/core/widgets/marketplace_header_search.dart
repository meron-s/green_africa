import 'package:flutter/material.dart';
import 'package:ecommerce_app_1/core/widgets/app_brand_logo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/search/presentation/screens/search_screen.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

/// Search field — filters the current page via [searchQueryProvider] as you type.
class MarketplaceSearchField extends ConsumerStatefulWidget {
  const MarketplaceSearchField({super.key});

  @override
  ConsumerState<MarketplaceSearchField> createState() =>
      _MarketplaceSearchFieldState();
}

class _MarketplaceSearchFieldState extends ConsumerState<MarketplaceSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _pushQuery(String value) {
    ref.read(searchQueryProvider.notifier).set(value);
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);

    ref.listen<String>(searchQueryProvider, (previous, next) {
      if (_controller.text == next) return;
      _controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    });

    if (_controller.text.isEmpty && query.isNotEmpty) {
      _controller.text = query;
    }

    return SizedBox(
      height: 42,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE5E7EB),
            width: 1,
          ),
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchScreen(initialQuery: _controller.text),
              ),
            );
          },
          child: AbsorbPointer(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                color: const Color(0xFF1F2937),
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: AppLocalizations.of(context)?.searchHint ??
                    'Search fresh produce, seeds, tools...',
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: const Color(0xFF9CA3AF),
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: Color(0xFF6B7280),
                  ),
                ),
                suffixIcon: query.trim().isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: Color(0xFF9CA3AF),
                        ),
                        onPressed: () {
                          _controller.clear();
                          _pushQuery('');
                        },
                        tooltip: AppLocalizations.of(context)?.clear ?? 'Clear',
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Logo + search in one row (Categories sliver header without separate leading).
class MarketplaceHeaderSearch extends StatelessWidget {
  const MarketplaceHeaderSearch({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: AppColors.logoHeaderBackground,
            child: SizedBox(
              width: 36,
              height: 36,
              child: AppBrandLogo.image(fit: BoxFit.contain),
            ),
          ),
        ),
        const SizedBox(width: 8),
        const Expanded(child: MarketplaceSearchField()),
        const SizedBox(width: 6),
      ],
    );
  }
}
