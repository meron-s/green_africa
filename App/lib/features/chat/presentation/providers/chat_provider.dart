import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ecommerce_app_1/features/chat/data/services/chat_service.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_room_model.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_message_model.dart';
import 'package:ecommerce_app_1/core/services/token_service.dart';

final chatServiceProvider = Provider<ChatService>((ref) => ChatService());

final unreadChatCountProvider = FutureProvider<int>((ref) async {
  final hasToken = await TokenService.hasToken();
  if (!hasToken) return 0;
  return ref.watch(chatServiceProvider).getUnreadCount();
});

final chatRoomsProvider = AsyncNotifierProvider<ChatRoomsNotifier, List<ChatRoom>>(
  ChatRoomsNotifier.new,
);

class ChatRoomsNotifier extends AsyncNotifier<List<ChatRoom>> {
  @override
  Future<List<ChatRoom>> build() async {
    final hasToken = await TokenService.hasToken();
    if (!hasToken) return [];
    return ref.watch(chatServiceProvider).getUserRooms();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return ref.read(chatServiceProvider).getUserRooms();
    });
  }

  Future<ChatRoom?> startOrGetChat({required String merchantId, String? productId}) async {
    final room = await ref.read(chatServiceProvider).startChat(
      merchantId: merchantId,
      productId: productId,
    );
    if (room != null) {
      await refresh();
    }
    return room;
  }
}

// Chat Messages Provider - Simple FutureProvider with manual polling
final chatMessagesProvider = FutureProvider.autoDispose.family<List<ChatMessage>, String>((ref, roomId) async {
  // Start auto-refresh timer (every 2 seconds)
  final timer = Timer.periodic(const Duration(seconds: 2), (timer) {
    ref.invalidateSelf();
  });
  ref.onDispose(() => timer.cancel());
  
  return ref.watch(chatServiceProvider).getMessages(roomId);
});
