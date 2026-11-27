import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/features/home/presentation/providers/bottom_nav_visibility_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/features/chat/presentation/widgets/messages_header_decorations.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';
import 'new_chat_list_screen.dart';

class ChatGatekeeperScreen extends ConsumerStatefulWidget {
  const ChatGatekeeperScreen({super.key});

  @override
  ConsumerState<ChatGatekeeperScreen> createState() => _ChatGatekeeperScreenState();
}

class _ChatGatekeeperScreenState extends ConsumerState<ChatGatekeeperScreen> {
  bool _isCheckingToken = true;
  bool _hasToken = false;

  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    final tokenExists = await TokenService.hasToken();
    if (mounted) {
      setState(() {
        _hasToken = tokenExists;
        _isCheckingToken = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.asData?.value;
    final bool isLoggedIn = (user != null) || _hasToken;

    if (_isCheckingToken && authState.isLoading) {
      return const Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF168442),
            strokeWidth: 2.5,
          ),
        ),
      );
    }

    if (isLoggedIn) {
      return const NewChatListScreen();
    }

    return const _GuestMessagesView();
  }
}

/// The Guest / Empty Messages State matching the reference design 1-to-1
class _GuestMessagesView extends ConsumerWidget {
  const _GuestMessagesView();

  static const Color primaryGreen = Color(0xFF168442);
  static const Color darkGreen = Color(0xFF075C32);
  static const Color titleGreen = Color(0xFF0D3B22);
  static const Color bodyColor = Color(0xFF4B5563);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mediaQuery = MediaQuery.of(context);
    final double topPadding = mediaQuery.padding.top;
    final double bottomPadding = mediaQuery.padding.bottom;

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
            height: 180 + topPadding,
            child: const CustomPaint(
              painter: MessagesHeaderWavePainter(),
            ),
          ),

          // 2. Main Scrollable Content
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - bottomPadding,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        children: [
                          // Header: Centered "Messages" Title
                          Padding(
                            padding: const EdgeInsets.only(top: 14, bottom: 24),
                            child: Center(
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
                          ),

                          const Spacer(flex: 2),

                          // Illustration: Modern green chat bubbles with dots & speed ticks
                          const Center(
                            child: MessagesChatIllustration(
                              width: 245,
                              height: 175,
                            ),
                          ),

                          const SizedBox(height: 32),

                          // Heading: "Chat with Merchants"
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              AppLocalizations.of(context)?.chatWithMerchants ?? "Chat with Merchants",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontWeight: FontWeight.w800,
                                fontSize: 24,
                                color: titleGreen,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Description: Explaining merchant inquiries and direct negotiations
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 36),
                            child: Text(
                              AppLocalizations.of(context)?.chatGatekeeperDesc ??
                                  "Sign in to send inquiries, ask questions about agricultural inputs, and negotiate directly with verified suppliers.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                                color: bodyColor,
                                height: 1.48,
                              ),
                            ),
                          ),

                          const SizedBox(height: 36),

                          // Main Action Button: Full-width rounded green gradient CTA
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Container(
                              height: 56,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF168442),
                                    Color(0xFF075C32),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: primaryGreen.withValues(alpha: 0.38),
                                    blurRadius: 18,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(28),
                                  onTap: () async {
                                    await Navigator.pushNamed(context, '/login');
                                    // Refresh auth state after returning
                                    ref.invalidate(authProvider);
                                    ref.read(chatContactsProvider.notifier).refresh();
                                    ref.read(unreadCountProvider.notifier).refresh();
                                    if (!context.mounted) return;
                                    final state = context.findAncestorStateOfType<_ChatGatekeeperScreenState>();
                                    state?._checkToken();
                                  },
                                  child: Center(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(
                                          Icons.chat_bubble_rounded,
                                          color: Colors.white,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          AppLocalizations.of(context)?.loginToStartChatting ??
                                              "Login to Start Chatting",
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                            letterSpacing: 0.2,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const Spacer(flex: 3),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
