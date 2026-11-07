import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/features/home/data/models/blog_model.dart';
import 'package:ecommerce_app_1/features/home/presentation/screens/blog_detail_screen.dart';

class AdsPopupWidget extends ConsumerStatefulWidget {
  final List<BlogModel> ads;
  final Duration showDelay;
  final Duration displayDuration;

  const AdsPopupWidget({
    super.key,
    required this.ads,
    this.showDelay = const Duration(seconds: 8),
    this.displayDuration = const Duration(seconds: 40),
  });

  @override
  ConsumerState<AdsPopupWidget> createState() => _AdsPopupWidgetState();
}

class _AdsPopupWidgetState extends ConsumerState<AdsPopupWidget>
    with SingleTickerProviderStateMixin {
  bool _isVisible = false;
  int _currentIndex = 0;
  Timer? _showTimer;
  Timer? _rotateTimer;
  Timer? _dismissTimer;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnim;
  final Map<String, double> _aspectRatioCache = {};

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut);

    _showTimer = Timer(widget.showDelay, () {
      if (mounted && widget.ads.isNotEmpty) {
        setState(() => _isVisible = true);
        _fadeController.forward();
        _startRotation();
        _startDismissTimer();
      }
    });
  }

  void _startRotation() {
    if (widget.ads.length <= 1) return;
    _rotateTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        _fadeController.reverse().then((_) {
          if (mounted) {
            setState(() => _currentIndex = (_currentIndex + 1) % widget.ads.length);
            _fadeController.forward();
          }
        });
      }
    });
  }

  void _startDismissTimer() {
    _dismissTimer = Timer(widget.displayDuration, () {
      if (mounted) {
        _closePopup();
      }
    });
  }

  void _closePopup() {
    _fadeController.reverse().then((_) {
      if (mounted) {
        setState(() => _isVisible = false);
      }
    });
  }

  @override
  void dispose() {
    _showTimer?.cancel();
    _rotateTimer?.cancel();
    _dismissTimer?.cancel();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible || widget.ads.isEmpty) return const SizedBox.shrink();

    final ad = widget.ads[_currentIndex % widget.ads.length];
    final size = MediaQuery.of(context).size;

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          GestureDetector(
            onTap: _closePopup,
            child: Container(
              width: size.width,
              height: size.height,
              color: Colors.black.withOpacity(0.55),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.1),
            child: FadeTransition(
              opacity: _fadeAnim,
              child: _buildAdCard(context, ad),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdCard(BuildContext context, BlogModel ad) {
    final size = MediaQuery.of(context).size;
    final isSingleAd = widget.ads.length == 1;

    return GestureDetector(
      onTap: () {
        _closePopup();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BlogDetailScreen(blog: ad)),
        );
      },
      child: Container(
        width: size.width * 0.82,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 8),
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: _buildAdaptiveAdImage(context, ad, isSingleAd: isSingleAd),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green.shade700,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      ad.category.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: _closePopup,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.4),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 12),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                isSingleAd ? 14 : 12,
                isSingleAd ? 10 : 8,
                isSingleAd ? 14 : 12,
                isSingleAd ? 10 : 8,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    ad.title,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isSingleAd ? 16 : 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A1A),
                      height: 1.1,
                    ),
                    maxLines: isSingleAd ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isSingleAd) const SizedBox(height: 6) else const SizedBox(height: 4),
                  Text(
                    _cleanHtmlText(ad.description),
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isSingleAd ? 11 : 10,
                      color: Colors.grey.shade600,
                      height: 1.3,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: isSingleAd ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (widget.ads.length > 1) ...[
                    const SizedBox(height: 6),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          widget.ads.length,
                          (i) => Container(
                            width: i == _currentIndex ? 16 : 5,
                            height: 5,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: BoxDecoration(
                              color: i == _currentIndex
                                ? Colors.green.shade700
                                : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(2.5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdaptiveAdImage(
    BuildContext context,
    BlogModel ad, {
    required bool isSingleAd,
  }) {
    final url = ad.firstImage;
    final screenSize = MediaQuery.of(context).size;
    final minHeight = isSingleAd ? 140.0 : 120.0;
    final maxHeight = screenSize.height * 0.45;
    const fallbackAspectRatio = 16 / 9;

    if (url.isEmpty) {
      return _buildPlaceholder(minHeight);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : (screenSize.width * 0.82);
        return FutureBuilder<double>(
          future: _getImageAspectRatio(context, url),
          builder: (context, snapshot) {
            final aspectRatio = snapshot.data ?? fallbackAspectRatio;
            var targetHeight = availableWidth / aspectRatio;
            targetHeight = targetHeight.clamp(minHeight, maxHeight);

            return SizedBox(
              width: double.infinity,
              height: targetHeight,
              child: Image.network(
                url,
                width: double.infinity,
                height: targetHeight,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholder(targetHeight),
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPlaceholder(targetHeight),
                      Center(
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<double> _getImageAspectRatio(BuildContext context, String url) async {
    final cached = _aspectRatioCache[url];
    if (cached != null) return cached;

    const fallbackAspectRatio = 16 / 9;
    final completer = Completer<double>();

    final imageProvider = NetworkImage(url);
    final stream = imageProvider.resolve(createLocalImageConfiguration(context));

    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, _) {
        final width = info.image.width.toDouble();
        final height = info.image.height.toDouble();
        final ratio = height == 0 ? fallbackAspectRatio : (width / height);
        _aspectRatioCache[url] = ratio;
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.complete(ratio);
      },
      onError: (Object _, StackTrace? __) {
        stream.removeListener(listener);
        if (!completer.isCompleted) completer.complete(fallbackAspectRatio);
      },
    );

    stream.addListener(listener);

    Future<void>.delayed(const Duration(seconds: 6)).then((_) {
      if (completer.isCompleted) return;
      stream.removeListener(listener);
      completer.complete(fallbackAspectRatio);
    });

    return completer.future;
  }

  Widget _buildPlaceholder(double height) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.green.shade50,
      child: Icon(Icons.eco_rounded, size: 60, color: Colors.green.shade200),
    );
  }

  String _cleanHtmlText(String htmlText) {
    final regex = RegExp(r'<[^>]*>');
    String cleanText = htmlText.replaceAll(regex, '');
    cleanText = cleanText
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'");
    cleanText = cleanText.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleanText;
  }
}
