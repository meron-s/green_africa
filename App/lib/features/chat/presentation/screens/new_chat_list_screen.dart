import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/utils/date_helper.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_thread_model.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/screens/product_threads_screen.dart';
import 'package:ecommerce_app_1/features/chat/presentation/widgets/messages_header_decorations.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/bottom_nav_visibility_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/home_providers.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class NewChatListScreen extends ConsumerWidget {
  const NewChatListScreen({super.key});

  static const Color primaryGreen = Color(0xFF168442);
  static const Color darkGreen = Color(0xFF075C32);
  static const Color titleGreen = Color(0xFF0D3B22);
  static const Color lightGreen = Color(0xFFE9F7EC);
  static const Color borderGreen = Color(0xFFC7EBD0);

  String _formatTime(DateTime? date) {
    if (date == null) return '';
    return DateHelper.formatSmartTime(date);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatContactsAsync = ref.watch(chatContactsProvider);
    final topPadding = MediaQuery.paddingOf(context).top;

    // Ensure bottom navigation bar is visible
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(bottomNavVisibleProvider.notifier).show();
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 1. Organic top curved wave wash & botanical leaves (reference artwork)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 140 + topPadding,
            child: const CustomPaint(
              painter: MessagesHeaderWavePainter(),
            ),
          ),

          // 2. Foreground Content
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Top Header Row
                Padding(
                  padding: const EdgeInsets.only(top: 14, left: 16, right: 16, bottom: 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Centered Title
                      Center(
                        child: Text(
                          AppLocalizations.of(context)?.messages ?? "Messages",
                          style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            color: darkGreen,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ),

                      // Trailing Refresh Icon Button
                      Align(
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              ref.read(chatContactsProvider.notifier).refresh();
                              ref.read(unreadCountProvider.notifier).refresh();
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.85),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: borderGreen.withValues(alpha: 0.6),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.refresh_rounded,
                                color: darkGreen,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Content Area: List or Empty State
                Expanded(
                  child: chatContactsAsync.when(
                    data: (contacts) {
                      if (contacts.isEmpty) {
                        return _buildEmptyState(context, ref);
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          await ref.read(chatContactsProvider.notifier).refresh();
                          await ref.read(unreadCountProvider.notifier).refresh();
                        },
                        color: primaryGreen,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 16,
                          ),
                          itemCount: contacts.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final contact = contacts[index];
                            return _buildContactCard(context, ref, contact);
                          },
                        ),
                      );
                    },
                    loading: () => const Center(
                      child: CircularProgressIndicator(
                        color: primaryGreen,
                        strokeWidth: 2.5,
                      ),
                    ),
                    error: (err, stack) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.error_outline_rounded,
                                size: 40,
                                color: Colors.red.shade400,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)?.unableToLoadMessages ?? "Unable to load messages",
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                                color: titleGreen,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context)?.checkNetworkTryAgain ?? "Please check your network connection and try again.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => ref.read(chatContactsProvider.notifier).refresh(),
                              icon: const Icon(Icons.refresh_rounded, size: 18),
                              label: Text(AppLocalizations.of(context)?.retry ?? "Retry"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const MessagesChatIllustration(
              width: 220,
              height: 160,
            ),
            const SizedBox(height: 28),
            Text(
              AppLocalizations.of(context)?.noConversationsYet ?? "No Conversations Yet",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: titleGreen,
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)?.noConversationsDesc ??
                  "Browse verified agricultural suppliers and start a conversation from any product page to discuss pricing and orders.",
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                color: const Color(0xFF4B5563),
                height: 1.48,
              ),
            ),
            const SizedBox(height: 32),
            Container(
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primaryGreen, darkGreen],
                ),
                borderRadius: BorderRadius.circular(25),
                boxShadow: [
                  BoxShadow(
                    color: primaryGreen.withValues(alpha: 0.30),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(25),
                  onTap: () {
                    // Switch to Home tab
                    ref.read(bottomNavIndexProvider.notifier).set(0);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.storefront_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)?.exploreMarketplace ?? "Explore Marketplace",
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactCard(BuildContext context, WidgetRef ref, ChatContact contact) {
    final bool hasUnread = contact.unreadCount > 0;
    final String initial = contact.displayName.isNotEmpty
        ? contact.displayName[0].toUpperCase()
        : 'M';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductThreadsScreen(
                merchantId: contact.userId,
                merchantName: contact.displayName,
              ),
            ),
          );
          ref.read(chatContactsProvider.notifier).refreshSilently();
          ref.read(unreadCountProvider.notifier).refresh();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasUnread ? borderGreen : const Color(0xFFE5E7EB).withValues(alpha: 0.8),
              width: hasUnread ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: hasUnread
                    ? primaryGreen.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Avatar with Online Indicator Dot
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF1BA754),
                          Color(0xFF075C32),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: primaryGreen.withValues(alpha: 0.20),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: contact.profilePicture != null &&
                            contact.profilePicture!.isNotEmpty
                        ? Image.network(
                            contact.profilePicture!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                initial,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              initial,
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 20,
                              ),
                            ),
                          ),
                  ),

                  // Online status indicator dot (verified agricultural supplier)
                  Positioned(
                    bottom: -1,
                    right: -1,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(width: 14),

              // Merchant Info & Last Message Preview
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name, Verified Badge & Timestamp
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  contact.displayName,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15.5,
                                    color: titleGreen,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 15,
                                color: primaryGreen,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formatTime(contact.lastMessageAt),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 11.5,
                            color: hasUnread ? primaryGreen : Colors.grey.shade500,
                            fontWeight: hasUnread ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    // Last message text and unread badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            contact.lastMessageText ??
                                (AppLocalizations.of(context)?.nProductsDiscussed(contact.threadCount) ??
                                    "${contact.threadCount} products discussed"),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              color: hasUnread
                                  ? const Color(0xFF1F2937)
                                  : const Color(0xFF6B7280),
                              fontWeight: hasUnread
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (hasUnread) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: primaryGreen,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              contact.unreadCount > 99
                                  ? '99+'
                                  : contact.unreadCount.toString(),
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
