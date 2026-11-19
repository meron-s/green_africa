import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce_app_1/core/utils/date_helper.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_message_model.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_thread_model.dart';
import 'package:ecommerce_app_1/features/chat/domain/models/chat_room_model.dart';

void main() {
  group('Chat Timezone and DateHelper Tests', () {
    test('parseUtcToLocal correctly converts UTC ISO string with Z to device local timezone', () {
      // 12:40 PM UTC
      const utcString = '2026-11-19T12:40:00.000Z';
      final localDate = DateHelper.parseUtcToLocal(utcString);

      // Verify that the parsed date is marked as local
      expect(localDate.isUtc, isFalse);

      // Verify the time difference matches the current system's timezone offset
      final expectedOffset = DateTime.now().timeZoneOffset;
      final utcEquivalent = DateTime.parse(utcString);
      expect(localDate.difference(utcEquivalent.toLocal()).inSeconds, 0);

      // Verify formatLocalTime formats this date without error
      final formatted = DateHelper.formatLocalTime(localDate);
      expect(formatted.isNotEmpty, isTrue);
    });

    test('parseUtcToLocal treats strings without timezone offset as UTC', () {
      const dbUtcString = '2026-11-19 12:40:00';
      final localDate = DateHelper.parseUtcToLocal(dbUtcString);
      expect(localDate.isUtc, isFalse);

      final explicitUtc = DateTime.parse('2026-11-19T12:40:00Z').toLocal();
      expect(localDate.hour, explicitUtc.hour);
      expect(localDate.minute, explicitUtc.minute);
    });

    test('formatLocalTime is idempotent and does not double-shift already local DateTime', () {
      final now = DateTime.now();
      expect(now.isUtc, isFalse);

      final formatted1 = DateHelper.formatLocalTime(now);
      final formatted2 = DateHelper.formatLocalTime(now.toLocal());
      expect(formatted1, equals(formatted2));
    });

    test('ChatMessage.fromJson correctly converts backend UTC timestamp to local DateTime', () {
      final json = {
        'id': 'msg-1',
        'threadId': 'thread-1',
        'senderId': 'user-1',
        'messageText': 'Hello',
        'createdAt': '2026-11-19T12:40:00.000Z',
      };

      final msg = ChatMessage.fromJson(json);
      expect(msg.createdAt.isUtc, isFalse);

      final expectedLocal = DateTime.parse('2026-11-19T12:40:00.000Z').toLocal();
      expect(msg.createdAt.year, expectedLocal.year);
      expect(msg.createdAt.month, expectedLocal.month);
      expect(msg.createdAt.day, expectedLocal.day);
      expect(msg.createdAt.hour, expectedLocal.hour);
      expect(msg.createdAt.minute, expectedLocal.minute);

      final formatted = DateHelper.formatLocalTime(msg.createdAt);
      expect(formatted, equals(DateHelper.formatLocalTime(expectedLocal)));
    });

    test('ChatThread.fromJson correctly converts lastMessageAt to local', () {
      final json = {
        'id': 'thread-1',
        'customerId': 'cust-1',
        'merchantId': 'merch-1',
        'productId': 'prod-1',
        'lastMessageAt': '2026-11-19T12:41:27.220Z',
      };

      final thread = ChatThread.fromJson(json);
      expect(thread.lastMessageAt, isNotNull);
      expect(thread.lastMessageAt!.isUtc, isFalse);

      final expected = DateTime.parse('2026-11-19T12:41:27.220Z').toLocal();
      expect(thread.lastMessageAt!.hour, expected.hour);
      expect(thread.lastMessageAt!.minute, expected.minute);
    });

    test('ChatRoom.fromJson correctly converts lastMessageAt to local', () {
      final json = {
        'id': 'room-1',
        'customerId': 'cust-1',
        'merchantId': 'merch-1',
        'lastMessageAt': '2026-11-19T12:41:27.220Z',
      };

      final room = ChatRoom.fromJson(json);
      expect(room.lastMessageAt, isNotNull);
      expect(room.lastMessageAt!.isUtc, isFalse);
    });

    test('Optimistic message remains consistent with received message', () {
      final optimisticNow = DateTime.now();
      final optimistic = ChatMessage(
        id: 'temp_1',
        roomId: 'thread-1',
        senderId: 'user-1',
        messageText: 'Testing',
        createdAt: optimisticNow,
      );

      expect(optimistic.createdAt.isUtc, isFalse);
      final formattedOptimistic = DateHelper.formatLocalTime(optimistic.createdAt);

      // Backend returns UTC timestamp for the same moment in time
      final serverUtcIso = optimisticNow.toUtc().toIso8601String();
      final serverMsg = ChatMessage.fromJson({
        'id': 'server_1',
        'threadId': 'thread-1',
        'senderId': 'user-1',
        'messageText': 'Testing',
        'createdAt': serverUtcIso,
      });

      final formattedServer = DateHelper.formatLocalTime(serverMsg.createdAt);
      expect(formattedServer, equals(formattedOptimistic));
    });
  });
}
