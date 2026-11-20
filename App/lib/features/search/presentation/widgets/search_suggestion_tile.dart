import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import '../../data/models/search_models.dart';

class SearchSuggestionTile extends StatelessWidget {
  final SearchSuggestion suggestion;
  final String query;
  final VoidCallback onTap;

  const SearchSuggestionTile({
    super.key,
    required this.suggestion,
    this.query = '',
    required this.onTap,
  });

  Widget _buildHighlightedText(String text, String highlight) {
    final cleanHighlight = highlight.trim().toLowerCase();
    if (cleanHighlight.isEmpty) {
      return Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF111827),
        ),
      );
    }

    final lowerText = text.toLowerCase();
    final tokens = cleanHighlight.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();

    // Check if query is in text
    final spans = <TextSpan>[];
    int start = 0;

    // Simple search for earliest matching token
    int earliestMatchIndex = -1;
    String matchedToken = '';

    for (final token in tokens) {
      final idx = lowerText.indexOf(token, start);
      if (idx != -1 && (earliestMatchIndex == -1 || idx < earliestMatchIndex)) {
        earliestMatchIndex = idx;
        matchedToken = token;
      }
    }

    if (earliestMatchIndex != -1) {
      if (earliestMatchIndex > 0) {
        spans.add(TextSpan(
          text: text.substring(0, earliestMatchIndex),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF111827),
          ),
        ));
      }
      final matchEnd = earliestMatchIndex + matchedToken.length;
      spans.add(TextSpan(
        text: text.substring(earliestMatchIndex, matchEnd),
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF176B3A),
        ),
      ));
      if (matchEnd < text.length) {
        spans.add(TextSpan(
          text: text.substring(matchEnd),
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF111827),
          ),
        ));
      }
    } else {
      spans.add(TextSpan(
        text: text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF111827),
        ),
      ));
    }

    return RichText(
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isProduct = suggestion.type == 'product';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        child: Row(
          children: [
            if (isProduct && suggestion.image != null && suggestion.image!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ImageHelper.buildNetworkImage(
                  url: suggestion.image!,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: isProduct ? const Color(0xFFE8F5E9) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isProduct ? Icons.search_rounded : Icons.local_offer_outlined,
                  size: 18,
                  color: isProduct ? const Color(0xFF176B3A) : const Color(0xFF6B7280),
                ),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHighlightedText(suggestion.text, query),
                  if (suggestion.category != null || suggestion.price != null || suggestion.brand != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (suggestion.category != null && suggestion.category!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: const Color(0xFFBBF7D0)),
                            ),
                            child: Text(
                              suggestion.category!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 10.5,
                                color: const Color(0xFF15803D),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (suggestion.brand != null && suggestion.brand!.isNotEmpty && suggestion.brand != suggestion.text) ...[
                          const SizedBox(width: 6),
                          Text(
                            suggestion.brand!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11.5,
                              color: const Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                        const Spacer(),
                        if (suggestion.price != null && suggestion.price! > 0)
                          Text(
                            'ETB ${suggestion.price!.toStringAsFixed(0)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF176B3A),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.north_west_rounded,
              size: 15,
              color: Color(0xFF9CA3AF),
            ),
          ],
        ),
      ),
    );
  }
}
