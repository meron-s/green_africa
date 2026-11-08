import 'dart:convert';
import 'package:flutter/material.dart';

class ImageHelper {
  ImageHelper._();

  /// Safely extracts an image URL from any raw value:
  /// Map (with secure_url, url, etc.), List, JSON string, or standard url string.
  static String? extractImageUrl(dynamic raw) {
    if (raw == null) return null;
    if (raw is List) {
      if (raw.isEmpty) return null;
      return extractImageUrl(raw.first);
    }
    if (raw is Map) {
      final candidate = raw['secure_url'] ??
          raw['url'] ??
          raw['image'] ??
          raw['imageUrl'] ??
          raw['path'] ??
          raw['image_url'];
      if (candidate != null) return extractImageUrl(candidate);
      return null;
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          return extractImageUrl(decoded);
        } catch (_) {
          final match = RegExp(r'''https?://[^\s,"'}]+''').firstMatch(trimmed);
          if (match != null) return match.group(0);
          return null;
        }
      }
      if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
        return trimmed;
      }
    }
    return null;
  }

  /// Automatically transforms image URLs (Cloudinary, Unsplash, etc.)
  /// into compressed, auto-formatted, high-performance web-optimized URLs.
  static String optimizeUrl(String? originalUrl, {int width = 360, int quality = 75}) {
    if (originalUrl == null || originalUrl.isEmpty) {
      return '';
    }

    final safe = extractImageUrl(originalUrl) ?? originalUrl.trim();
    if (safe.isEmpty || (!safe.startsWith('http://') && !safe.startsWith('https://'))) {
      return '';
    }

    final trimmed = safe;

    // 1. Cloudinary Optimization (auto format WebP, auto quality, max width)
    if (trimmed.contains('res.cloudinary.com') && trimmed.contains('/upload/')) {
      if (!trimmed.contains('w_')) {
        return trimmed.replaceFirst('/upload/', '/upload/f_auto,q_auto:eco,w_$width,c_limit/');
      }
    }

    // 2. Unsplash Optimization (fast load: target width & quality)
    if (trimmed.contains('images.unsplash.com')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null) {
        final queryParams = Map<String, String>.from(uri.queryParameters);
        queryParams['auto'] = 'format';
        queryParams['fit'] = 'crop';
        queryParams['w'] = width.toString();
        queryParams['q'] = quality.toString();
        return uri.replace(queryParameters: queryParams).toString();
      }
    }

    return trimmed;
  }

  /// Builds a high-performance network image widget with size limits and caching.
  static Widget buildNetworkImage({
    String? url,
    String? imageUrl,
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    int cacheWidth = 360,
    int? cacheHeight,
    Widget? placeholder,
    Widget? errorWidget,
    BorderRadius? borderRadius,
  }) {
    final raw = (url != null && url.isNotEmpty) ? url : (imageUrl ?? '');
    final safeUrl = extractImageUrl(raw);

    if (safeUrl == null || safeUrl.isEmpty) {
      return errorWidget ??
          Container(
            width: width,
            height: height,
            color: Colors.grey.shade200,
            child: const Icon(
              Icons.eco_rounded,
              color: Color(0xFF2D7D46),
              size: 36,
            ),
          );
    }

    final optimized = optimizeUrl(safeUrl, width: cacheWidth);
    final targetUrl = optimized.isNotEmpty ? optimized : safeUrl;
    final int resolvedCacheHeight = cacheHeight ?? (cacheWidth * 1.3).round();

    Widget imageWidget = Image.network(
      targetUrl,
      fit: fit,
      width: width,
      height: height,
      cacheWidth: cacheWidth,
      cacheHeight: resolvedCacheHeight,
      filterQuality: FilterQuality.low,
      gaplessPlayback: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) {
          return child;
        }
        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          child: frame == null
              ? (placeholder ??
                  Container(
                    width: width,
                    height: height,
                    color: const Color(0xFFF3F9F4),
                    child: const Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFF168442),
                        ),
                      ),
                    ),
                  ))
              : child,
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return errorWidget ??
            Container(
              width: width,
              height: height,
              color: Colors.grey.shade200,
              child: const Icon(
                Icons.eco_rounded,
                color: Color(0xFF2D7D46),
                size: 36,
              ),
            );
      },
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}
