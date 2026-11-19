import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/image_helper.dart';
import '../../data/models/search_models.dart';

class SearchSuggestionTile extends StatelessWidget {
  final SearchSuggestion suggestion;
  final VoidCallback onTap;

  const SearchSuggestionTile({
    super.key,
    required this.suggestion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isProduct = suggestion.type == 'product';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            if (isProduct && suggestion.image != null && suggestion.image!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ImageHelper.buildNetworkImage(
                  url: suggestion.image!,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              )
            else
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isProduct ? const Color(0xFFE8F5E9) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isProduct ? Icons.search_rounded : Icons.local_offer_outlined,
                  size: 20,
                  color: isProduct ? const Color(0xFF176B3A) : const Color(0xFF6B7280),
                ),
              ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    suggestion.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF111827),
                    ),
                  ),
                  if (suggestion.category != null || suggestion.price != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        if (suggestion.category != null && suggestion.category!.isNotEmpty)
                          Text(
                            suggestion.category!,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: const Color(0xFF6B7280),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        if (suggestion.category != null && suggestion.price != null)
                          const Text(' • ', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                        if (suggestion.price != null)
                          Text(
                            'ETB ${suggestion.price!.toStringAsFixed(0)}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF176B3A),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const Icon(
              Icons.north_west_rounded,
              size: 16,
              color: Color(0xFF9CA3AF),
            ),
          ],
        ),
      ),
    );
  }
}
