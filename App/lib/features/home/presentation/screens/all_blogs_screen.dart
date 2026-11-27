import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/features/home/data/models/blog_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/features/home/presentation/screens/blog_detail_screen.dart';
import 'package:ecommerce_app_1/core/services/navigation_service.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class AllBlogsScreen extends ConsumerWidget {
  const AllBlogsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final blogsAsync = ref.watch(blogsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => NavigationService().goHome(),
          child: Icon(Icons.arrow_back_ios_rounded, color: Colors.green.shade700),
        ),
        title: Text(
          l10n?.adsTitle ?? 'Ads',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.green.shade900,
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: blogsAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: Colors.green.shade600),
        ),
        error: (_, __) => Center(
          child: Text(
            l10n?.errorLoadingAds ?? 'Error loading ads',
            style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade600),
          ),
        ),
        data: (blogs) {
          if (blogs.isEmpty) {
            return Center(
              child: Text(
                l10n?.noAdsAvailable ?? 'No ads available',
                style: GoogleFonts.plusJakartaSans(color: Colors.grey.shade600),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await ref.refresh(blogsProvider.future);
            },
            color: Colors.green.shade700,
            backgroundColor: Colors.white,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: blogs.length,
              itemBuilder: (context, index) {
                final blog = blogs[index];
                return _buildBlogCard(context, blog);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildBlogCard(BuildContext context, BlogModel blog) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BlogDetailScreen(blog: blog)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: blog.firstImage.isNotEmpty
                  ? Image.network(
                      blog.firstImage,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: double.infinity,
                        height: 220,
                        color: Colors.green.shade50,
                        child: Icon(Icons.eco_rounded, size: 60, color: Colors.green.shade200),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: 220,
                      color: Colors.green.shade50,
                      child: Icon(Icons.eco_rounded, size: 60, color: Colors.green.shade200),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      blog.category.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.green.shade700,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Title
                  Text(
                    blog.title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1A1A1A),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  // Description
                  Text(
                    _cleanHtmlText(blog.description),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      height: 1.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 12),
                  // Date only (removed "By Admin")
                  Text(
                    _formatDate(blog.createdAt),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _cleanHtmlText(String htmlText) {
    // Remove HTML tags
    final regex = RegExp(r'<[^>]*>');
    String cleanText = htmlText.replaceAll(regex, '');
    
    // Decode HTML entities
    cleanText = cleanText
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'");
    
    // Remove extra whitespace
    cleanText = cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    return cleanText;
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
