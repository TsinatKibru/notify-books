import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _monthFormat = DateFormat('MMMM yyyy');
  static final DateFormat _dayMonthFormat = DateFormat('MMM d');

  /// Format timestamp to time (e.g., "10:24 AM")
  static String formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return _timeFormat.format(date);
  }

  /// Format timestamp to full date (e.g., "Jun 20, 2024")
  static String formatDate(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return _dateFormat.format(date);
  }

  /// Format timestamp to month (e.g., "January 2024")
  static String formatMonth(DateTime date) {
    return _monthFormat.format(date);
  }

  /// Format timestamp to day-month (e.g., "Jun 20")
  static String formatDayMonth(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return _dayMonthFormat.format(date);
  }

  /// Get date divider label (TODAY, YESTERDAY, or date)
  static String getDateDivider(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return 'TODAY';
    } else if (transactionDate == yesterday) {
      return 'YESTERDAY';
    } else {
      return formatDayMonth(timestamp).toUpperCase();
    }
  }

  /// Check if two timestamps are on the same day
  static bool isSameDay(int timestamp1, int timestamp2) {
    final date1 = DateTime.fromMillisecondsSinceEpoch(timestamp1);
    final date2 = DateTime.fromMillisecondsSinceEpoch(timestamp2);

    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  /// Get start of month timestamp
  static int getMonthStart(DateTime date) {
    return DateTime(date.year, date.month, 1).millisecondsSinceEpoch;
  }

  /// Get end of month timestamp
  static int getMonthEnd(DateTime date) {
    return DateTime(date.year, date.month + 1, 0, 23, 59, 59)
        .millisecondsSinceEpoch;
  }

  /// Get week number in month
  static int getWeekOfMonth(DateTime date) {
    final firstDayOfMonth = DateTime(date.year, date.month, 1);
    final daysDifference = date.difference(firstDayOfMonth).inDays;
    return (daysDifference / 7).floor() + 1;
  }
}
