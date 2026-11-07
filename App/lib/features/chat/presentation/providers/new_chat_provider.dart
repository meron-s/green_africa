import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/features/chat/data/services/chat_socket_service.dart';
import 'package:ecommerce_app_1/features/chat/data/services/new_chat_service.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_thread_model.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_message_model.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';

final newChatServiceProvider = Provider<NewChatService>((ref) => NewChatService());

final chatSocketServiceProvider = Provider<ChatSocketService>((ref) {
  final service = ChatSocketService();
  ref.onDispose(service.dispose);
  return service;
});

final chatThreadUpdatesProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final service = ref.watch(chatSocketServiceProvider);
  service.connect();
  return service.threadUpdates;
});

final chatUnreadUpdatesProvider = StreamProvider<int>((ref) {
  final service = ref.watch(chatSocketServiceProvider);
  service.connect();
  return service.unreadCounts;
});

// Unread count provider
final unreadCountProvider = AsyncNotifierProvider<UnreadCountNotifier, int>(
  UnreadCountNotifier.new,
);

class UnreadCountNotifier extends AsyncNotifier<int> {
  @override
  Future<int> build() async {
    final socket = ref.watch(chatSocketServiceProvider);
    socket.connect();

    ref.listen(chatUnreadUpdatesProvider, (previous, next) {
      if (next.hasValue && next.value != null) {
        state = AsyncValue.data(next.value!);
      }
    });

    final hasToken = await TokenService.hasToken();
    if (!hasToken) return 0;
    return ref.watch(newChatServiceProvider).getUnreadCount();
  }

  void setCount(int count) {
    state = AsyncValue.data(count);
  }

  Future<void> refresh() async {
    try {
      final count = await ref.read(newChatServiceProvider).getUnreadCount();
      state = AsyncValue.data(count);
    } catch (_) {}
  }
}

// Chat contacts list provider
final chatContactsProvider = AsyncNotifierProvider<ChatContactsNotifier, List<ChatContact>>(
  ChatContactsNotifier.new,
);

class ChatContactsNotifier extends AsyncNotifier<List<ChatContact>> {
  @override
  Future<List<ChatContact>> build() async {
    final socket = ref.watch(chatSocketServiceProvider);
    socket.connect();

    ref.listen(chatThreadUpdatesProvider, (_, __) {
      refreshSilently();
    });

    final hasToken = await TokenService.hasToken();
    if (!hasToken) return [];
    return ref.watch(newChatServiceProvider).getMyChatList();
  }

  Future<void> refreshSilently() async {
    try {
      final list = await ref.read(newChatServiceProvider).getMyChatList();
      state = AsyncValue.data(list);
    } catch (_) {}
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return ref.read(newChatServiceProvider).getMyChatList();
    });
  }
}

// Product threads with specific merchant provider
final productThreadsProvider = FutureProvider.autoDispose.family<List<ChatThread>, String>((ref, merchantId) async {
  final socket = ref.watch(chatSocketServiceProvider);
  socket.connect();

  ref.listen(chatThreadUpdatesProvider, (_, __) {
    ref.invalidateSelf();
  });

  return ref.watch(newChatServiceProvider).getProductThreads(merchantId);
});

// Thread messages provider - initial/fallback load only. Live updates append through Socket.IO.
final threadMessagesProvider = FutureProvider.autoDispose.family<List<ChatMessage>, String>((ref, threadId) async {
  final messages = await ref.watch(newChatServiceProvider).getThreadMessages(threadId);
  ref.invalidate(unreadCountProvider);
  ref.invalidate(chatContactsProvider);
  return messages;
});

// Helper to send message - returns future, manually refresh after
final sendThreadMessageProvider = Provider<NewChatService>((ref) => ref.watch(newChatServiceProvider));
