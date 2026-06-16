import 'package:intl/intl.dart';

class AppDateUtils {
  static String formatDate(DateTime? date, {String format = 'dd MMM yyyy'}) {
    if (date == null) return 'N/A';
    return DateFormat(format).format(date);
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return 'N/A';
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  static String formatTime(String? timeStr) {
    if (timeStr == null) return 'N/A';
    try {
      final parts = timeStr.split(':');
      final dt = DateTime(0, 0, 0, int.parse(parts[0]), int.parse(parts[1]));
      return DateFormat('hh:mm a').format(dt);
    } catch (_) {
      return timeStr;
    }
  }

  static String relativeTime(DateTime date) {
    final now = DateTime.now();
    final diff = date.difference(now);

    if (diff.inDays > 0) {
      if (diff.inDays == 1) return 'Tomorrow';
      if (diff.inDays < 7) return 'In ${diff.inDays} days';
      return formatDate(date);
    } else if (diff.inDays == 0 && diff.inHours > 0) {
      return 'In ${diff.inHours} hours';
    } else if (diff.inDays < 0) {
      final abs = diff.inDays.abs();
      if (abs == 1) return 'Yesterday';
      if (abs < 7) return '$abs days ago';
      return formatDate(date);
    }
    return 'Today';
  }

  static bool isDeadlineSoon(DateTime? deadline, {int days = 3}) {
    if (deadline == null) return false;
    final diff = deadline.difference(DateTime.now()).inDays;
    return diff >= 0 && diff <= days;
  }

  static bool isOverdue(DateTime? deadline) {
    if (deadline == null) return false;
    return deadline.isBefore(DateTime.now());
  }

  static String monthYear(DateTime date) {
    return DateFormat('MMM yyyy').format(date);
  }

  static List<DateTime> getLast12Months() {
    final now = DateTime.now();
    return List.generate(12, (i) {
      return DateTime(now.year, now.month - i, 1);
    }).reversed.toList();
  }
}
