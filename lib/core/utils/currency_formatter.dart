import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat('#,##0.00', 'en_US');

  /// Format amount as ETB with sign
  static String formatWithSign(double amount, String type) {
    final sign = type == 'credit' ? '+' : '−';
    return '$sign${formatETB(amount)}';
  }

  /// Format amount as ETB without sign
  static String formatETB(double amount) {
    return 'ETB ${_formatter.format(amount)}';
  }

  /// Format amount as plain number with commas
  static String formatPlain(double amount) {
    return _formatter.format(amount);
  }

  /// Format amount in Amharic style (if needed in future)
  static String formatAmharic(double amount) {
    return '${_formatter.format(amount)} ብር';
  }

  /// Parse amount string (removes commas and ETB/Birr)
  static double? parseAmount(String amountString) {
    final cleaned = amountString
        .replaceAll('ETB', '')
        .replaceAll('Birr', '')
        .replaceAll('ብር', '')
        .replaceAll(',', '')
        .replaceAll('+', '')
        .replaceAll('−', '')
        .replaceAll('-', '')
        .trim();

    return double.tryParse(cleaned);
  }
}
