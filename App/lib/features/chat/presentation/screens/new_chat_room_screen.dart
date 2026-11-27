import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ecommerce_app_1/core/constants/app_colors.dart';
import 'package:ecommerce_app_1/core/utils/date_helper.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_message_model.dart';
import 'package:ecommerce_app_1/features/chat/data/services/chat_socket_service.dart';
import 'package:ecommerce_app_1/features/chat/presentation/providers/new_chat_provider.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';
import 'package:ecommerce_app_1/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecommerce_app_1/l10n/app_localizations.dart';

class NewChatRoomScreen extends ConsumerStatefulWidget {
  final String threadId;
  final String productTitle;
  final String merchantName;

  const NewChatRoomScreen({
    super.key,
    required this.threadId,
    required this.productTitle,
    required this.merchantName,
  });

  @override
  ConsumerState<NewChatRoomScreen> createState() => _NewChatRoomScreenState();
}

class _NewChatRoomScreenState extends ConsumerState<NewChatRoomScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  late final ChatSocketService _socketService;
  StreamSubscription<ChatMessage>? _messageSubscription;
  StreamSubscription<Map<String, dynamic>>? _readSubscription;
  String _currentUserId = '';
  String _currentUserRole = '';
  bool get _isMonitor => _currentUserRole.trim().toLowerCase() == 'superadmin';
  bool get _isMerchantUser => _currentUserRole.trim().toLowerCase() == 'merchant' || _currentUserRole.trim().toLowerCase() == 'admin';
  bool _isLoading = true;
  String? _error;

  bool _isMe(ChatMessage msg) {
    if (_currentUserId.isNotEmpty && msg.senderId.isNotEmpty) {
      return msg.senderId.trim().toLowerCase() == _currentUserId.trim().toLowerCase();
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _socketService = ref.read(chatSocketServiceProvider);
    final authUser = ref.read(authProvider).asData?.value;
    if (authUser != null) {
      _currentUserId = authUser.id;
      _currentUserRole = authUser.role;
    }
    _initChat();
  }

  Future<void> _initChat() async {
    final uid = await TokenService.getUserId();
    final role = await TokenService.getUserRole();
    if (mounted) {
      setState(() {
        if (uid != null && uid.isNotEmpty) _currentUserId = uid;
        if (role != null && role.isNotEmpty) _currentUserRole = role;
      });
    }
    _connectRealtime();
    await _loadInitialMessages();
  }

  Future<void> _loadInitialMessages() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final messages = await ref
          .read(newChatServiceProvider)
          .getThreadMessages(widget.threadId);
      _mergeMessages(messages, scrollIfAtBottom: true);

      // Auto mark read on initial open
      if (!_isMonitor) {
        final socketService = ref.read(chatSocketServiceProvider);
        socketService.markThreadRead(widget.threadId);
        ref.read(newChatServiceProvider).markThreadAsRead(widget.threadId);
        ref.read(unreadCountProvider.notifier).refresh();
        ref.read(chatContactsProvider.notifier).refreshSilently();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _connectRealtime() async {
    final socketService = ref.read(chatSocketServiceProvider);
    await socketService.joinThread(widget.threadId);
    if (!_isMonitor) {
      socketService.markThreadRead(widget.threadId);
      ref.read(newChatServiceProvider).markThreadAsRead(widget.threadId);
    }

    _messageSubscription?.cancel();
    _messageSubscription = socketService.messages.listen((message) {
      if (!mounted) return;
      if (message.roomId != widget.threadId) return;

      final isFromOther = !_isMe(message);
      _appendOrUpdateMessage(message, scrollIfAtBottom: true);

      if (isFromOther && !_isMonitor) {
        socketService.markThreadRead(widget.threadId);
        ref.read(newChatServiceProvider).markThreadAsRead(widget.threadId);
        ref.read(unreadCountProvider.notifier).refresh();
        ref.read(chatContactsProvider.notifier).refreshSilently();
      }
    });

    _readSubscription?.cancel();
    _readSubscription = socketService.reads.listen((event) {
      if (!mounted) return;
      final threadId = event['threadId']?.toString();
      if (threadId != widget.threadId) return;

      final readerId = event['userId']?.toString();

      setState(() {
        for (var i = 0; i < _messages.length; i++) {
          if (readerId == null || _messages[i].senderId != readerId) {
            _messages[i] = _messages[i].copyWith(isRead: true);
          }
        }
      });
    });
  }

  void _appendOrUpdateMessage(ChatMessage incoming, {bool scrollIfAtBottom = true}) {
    if (!mounted) return;
    final shouldScroll = scrollIfAtBottom && _isNearBottom();

    setState(() {
      final existingIndex = _messages.indexWhere((m) => m.id == incoming.id);
      if (existingIndex != -1) {
        _messages[existingIndex] = incoming;
      } else {
        // Check if there's a temporary message matching this text
        final tempIndex = _messages.indexWhere(
          (m) => m.id.startsWith('temp_') && m.messageText == incoming.messageText,
        );
        if (tempIndex != -1) {
          _messages[tempIndex] = incoming;
        } else {
          _messages.add(incoming);
        }
      }
    });

    if (shouldScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  void _mergeMessages(
    List<ChatMessage> incoming, {
    required bool scrollIfAtBottom,
  }) {
    if (!mounted || incoming.isEmpty) return;

    final shouldScroll = scrollIfAtBottom && _isNearBottom();
    final byId = {for (final message in _messages) message.id: message};

    for (final message in incoming) {
      if (message.id.isNotEmpty) {
        byId[message.id] = message;
      }
    }

    final merged = byId.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    setState(() {
      _messages
        ..clear()
        ..addAll(merged);
    });

    if (shouldScroll) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  bool _isNearBottom() {
    if (!_scrollController.hasClients) return true;
    final position = _scrollController.position;
    return position.maxScrollExtent - position.pixels < 120;
  }

  @override
  void dispose() {
    _socketService.leaveThread(widget.threadId);
    _messageSubscription?.cancel();
    _readSubscription?.cancel();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    if (_isMonitor) return; // SuperAdmin platform monitoring is read-only
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();

    // 1. Optimistic append (Telegram-like instant feedback)
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final effectiveRole = _currentUserRole.isNotEmpty
        ? _currentUserRole
        : (_isMerchantUser ? 'merchant' : 'user');
    final optimisticMsg = ChatMessage(
      id: tempId,
      roomId: widget.threadId,
      senderId: _currentUserId,
      senderRole: effectiveRole,
      messageText: text,
      messageType: 'text',
      isRead: false,
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages.add(optimisticMsg);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

    try {
      final socketConfirmed = await _socketService.sendThreadMessage(
        threadId: widget.threadId,
        messageText: text,
      );

      if (socketConfirmed != null) {
        _replaceTempMessage(tempId, socketConfirmed);
      } else {
        // Fallback to REST API
        final restConfirmed = await ref.read(newChatServiceProvider).sendMessage(
              threadId: widget.threadId,
              messageText: text,
            );
        if (restConfirmed != null) {
          _replaceTempMessage(tempId, restConfirmed);
        }
      }

      ref.read(chatContactsProvider.notifier).refreshSilently();
    } catch (e) {
      print('Failed to send: $e');
    }
  }

  void _replaceTempMessage(String tempId, ChatMessage confirmed) {
    if (!mounted) return;
    setState(() {
      final idx = _messages.indexWhere((m) => m.id == tempId);
      if (idx != -1) {
        _messages[idx] = confirmed;
      } else {
        final existing = _messages.indexWhere((m) => m.id == confirmed.id);
        if (existing == -1) {
          _messages.add(confirmed);
        }
      }
    });
  }

  String _formatTime(DateTime? date) {
    if (date == null) return '';
    return DateHelper.formatLocalTime(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.merchantName,
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: AppColors.slate900,
              ),
            ),
            Row(
              children: [
                if (!_isMerchantUser) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.emerald100.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: AppColors.emerald200.withValues(alpha: 0.8)),
                    ),
                    child: Text(
                      AppLocalizations.of(context)?.moaVerified ?? 'MoA Verified',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emerald800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.blue50,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: AppColors.blue200),
                    ),
                    child: Text(
                      AppLocalizations.of(context)?.customerRole ?? 'Customer',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: AppColors.blue700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    widget.productTitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.slate500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_isMonitor)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.blue50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.blue200),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.remove_red_eye_outlined, size: 14, color: AppColors.blue600),
                      const SizedBox(width: 4),
                      Text(
                        AppLocalizations.of(context)?.monitorMode ?? 'Monitor',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.blue700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: Builder(
              builder: (context) {
                if (_isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primaryGreen),
                  );
                }

                if (_error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
                        const SizedBox(height: 12),
                        Text(
                          AppLocalizations.of(context)?.errorWithMessage(_error!) ?? 'Error: $_error',
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _loadInitialMessages,
                          child: Text(AppLocalizations.of(context)?.retry ?? 'Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (_messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context)?.noMessagesYet ?? "No messages yet",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(context)?.startConversation ?? "Start the conversation!",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    final role = (message.senderRole ?? '').toLowerCase();
                    final isCustomer = role == 'customer' || role == 'user';
                    final isOwnMessage = _isMe(message);
                    final isRightSide = _isMonitor ? isCustomer : isOwnMessage;

                    final String? tagLabel = _isMonitor
                        ? (isCustomer
                            ? '${AppLocalizations.of(context)?.customerRole ?? 'Customer'} • ${message.senderFirstname ?? (AppLocalizations.of(context)?.customerRole ?? 'Customer')}'
                            : 'Merchant • ${message.senderFirstname ?? widget.merchantName}')
                        : null;

                    return Padding(
                      key: ValueKey(message.id),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Align(
                        alignment: isRightSide
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isRightSide
                                ? (_isMonitor
                                    ? AppColors.emerald600
                                    : AppColors.primaryGreen)
                                : Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isRightSide ? 16 : 4),
                              bottomRight: Radius.circular(isRightSide ? 4 : 16),
                            ),
                            border: isRightSide
                                ? null
                                : Border.all(
                                    color: AppColors.slate200.withValues(alpha: 0.8),
                                  ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: isRightSide
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.start,
                            children: [
                              if (_isMonitor && tagLabel != null) ...[
                                Text(
                                  tagLabel,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: isRightSide
                                        ? AppColors.emerald100
                                        : AppColors.accentGreen,
                                  ),
                                ),
                                const SizedBox(height: 2),
                              ],
                              Text(
                                message.messageText,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 14,
                                  color: isRightSide
                                      ? Colors.white
                                      : const Color(0xFF1B1B1B),
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _formatTime(message.createdAt),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: isRightSide
                                          ? Colors.white.withValues(alpha: 0.8)
                                          : Colors.grey.shade600,
                                    ),
                                  ),
                                  if (isRightSide) ...[
                                    const SizedBox(width: 4),
                                    if (message.id.startsWith('temp_'))
                                      Icon(
                                        Icons.access_time_rounded,
                                        size: 13,
                                        color: Colors.white.withValues(alpha: 0.7),
                                      )
                                    else if (message.isRead)
                                      Icon(
                                        Icons.done_all_rounded,
                                        size: 15,
                                        color: _isMonitor
                                            ? AppColors.emerald100
                                            : const Color(0xFF67E8F9), // Telegram/WhatsApp style cyan seen double check
                                      )
                                    else
                                      Icon(
                                        Icons.done_rounded,
                                        size: 14,
                                        color: Colors.white.withValues(alpha: 0.85),
                                      ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Input Area (Only for regular users) or Monitoring banner (for SuperAdmin)
          if (_isMonitor)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: AppColors.emerald500,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        AppLocalizations.of(context)?.superAdminMonitorBanner ??
                            'SuperAdmin Read-Only Monitoring Mode • Customer (Right) • Merchant (Left)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.slate600,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)?.typeMessageHint ?? 'Type a message...',
                        hintStyle: GoogleFonts.plusJakartaSans(
                          color: Colors.grey.shade500,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: AppColors.primaryGreen,
                    radius: 24,
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
