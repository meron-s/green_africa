import 'package:intl/intl.dart';

/// Comprehensive date and timezone utility for Green Africa Farm Flutter app.
/// Ensures that all UTC timestamps stored in the backend and database
/// are parsed as UTC and converted to the device's local timezone.
class DateHelper {
  DateHelper._();

  /// Parses a UTC timestamp (String, DateTime, or num) and returns a local [DateTime].
  /// If the string lacks a timezone offset or 'Z', it treats it as UTC per specification.
  static DateTime parseUtcToLocal(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value.toLocal();
    final raw = value.toString().trim();
    if (raw.isEmpty) return DateTime.now();

    try {
      DateTime dt;
      if (!raw.endsWith('Z') && !raw.contains('+') && !RegExp(r'-\d\d:?\d\d$').hasMatch(raw)) {
        dt = DateTime.parse('${raw.replaceFirst(' ', 'T')}Z');
      } else {
        dt = DateTime.parse(raw);
      }
      return dt.toLocal();
    } catch (_) {
      try {
        return DateTime.parse(raw).toLocal();
      } catch (_) {
        return DateTime.now();
      }
    }
  }

  /// Parses an optional UTC timestamp and returns a local [DateTime], or null if absent.
  static DateTime? parseOptionalUtcToLocal(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value.toLocal();
    final raw = value.toString().trim();
    if (raw.isEmpty) return null;

    try {
      DateTime dt;
      if (!raw.endsWith('Z') && !raw.contains('+') && !RegExp(r'-\d\d:?\d\d$').hasMatch(raw)) {
        dt = DateTime.parse('${raw.replaceFirst(' ', 'T')}Z');
      } else {
        dt = DateTime.parse(raw);
      }
      return dt.toLocal();
    } catch (_) {
      try {
        return DateTime.parse(raw).toLocal();
      } catch (_) {
        return null;
      }
    }
  }

  /// Formats a time into local 12-hour format with AM/PM (e.g. "03:40 PM").
  /// Guarantees that [date.toLocal()] is called to match the device local time.
  static String formatLocalTime(DateTime? date) {
    if (date == null) return '';
    return DateFormat.jm().format(date.toLocal());
  }

  /// Formats a timestamp for chat conversations and list items in the device's local timezone.
  /// - Same day: "03:40 PM"
  /// - Yesterday: "Yesterday"
  /// - Within 7 days: "Wed"
  /// - Older: "Nov 19"
  static String formatSmartTime(DateTime? date) {
    if (date == null) return '';
    final local = date.toLocal();
    final now = DateTime.now();

    final isSameDay = now.year == local.year && now.month == local.month && now.day == local.day;
    if (isSameDay) {
      return DateFormat.jm().format(local);
    }

    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = yesterday.year == local.year && yesterday.month == local.month && yesterday.day == local.day;
    if (isYesterday) {
      return 'Yesterday';
    }

    final diff = now.difference(local);
    if (diff.inDays < 7 && diff.inDays >= 0) {
      return DateFormat.E().format(local);
    }

    return DateFormat('MMM d').format(local);
  }
}
