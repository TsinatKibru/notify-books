import '../models/transaction_model.dart';
import '../models/parser_pattern_model.dart';

class NotificationParser {
  // Package name to source mapping
  static const Map<String, String> _packageSourceMap = {
    'com.ethiotelecom.telebirr': 'telebirr',
    'com.cbe.mobilebanking': 'cbe',
    'com.awashbank.mobilebanking': 'awash',
    'com.dashenbank.mobilebanking': 'dashen',
    'com.bankofabyssinia': 'boa',
    'com.boa.mobilebanking': 'boa',
    'com.android.mms': 'sms',
    'com.google.android.apps.messaging': 'sms',
  };

  // Financial keywords for quick filtering
  static const List<String> _financialKeywords = [
    'etb',
    'birr',
    'credited',
    'debited',
    'received',
    'sent',
    'transferred',
    'withdrawn',
    'deposited',
    'paid',
    'payment',
  ];

  /// Parse notification and extract transaction
  /// Returns null if the notification is not financial
  static TransactionModel? parse(
    String packageName,
    String title,
    String body,
    List<ParserPatternModel> patterns,
  ) {
    // Step 1: Combine title + body for matching
    final combinedText = '$title $body';
    final lowerText = combinedText.toLowerCase();

    // Step 2: Quick filter - check if it contains financial keywords
    final hasFinancialKeyword = _financialKeywords.any(
      (keyword) => lowerText.contains(keyword),
    );

    if (!hasFinancialKeyword) {
      return null;
    }

    // Step 3: Try to match against patterns
    for (final pattern in patterns) {
      if (!pattern.isActive) continue;

      try {
        final regex = RegExp(pattern.pattern, caseSensitive: false);
        final match = regex.firstMatch(lowerText);

        if (match != null && match.groupCount >= 1) {
          // Step 4: Extract amount from first capture group
          final amountString = match.group(1);
          if (amountString == null) continue;

          // Step 5: Parse amount (remove commas)
          final cleanAmount = amountString.replaceAll(',', '');
          final amount = double.tryParse(cleanAmount);

          if (amount == null || amount <= 0) continue;

          // Step 6: Determine source with priority: content analysis > package name > pattern label
          String source = _detectSourceFromContent(lowerText, packageName);
          
          // If we couldn't detect from content, use package mapping
          if (source == 'unknown') {
            source = _packageSourceMap[packageName] ?? 'unknown';
          }
          
          // If still unknown or SMS, use the pattern's source label
          if (source == 'unknown' || source == 'sms') {
            source = pattern.sourceLabel.isNotEmpty ? pattern.sourceLabel : 'sms';
          }

          // Step 7: Extract description from title or body
          String description = _extractDescription(
            title,
            body,
            pattern.transactionType,
            amount,
          );

          // Construct and return TransactionModel
          final now = DateTime.now().millisecondsSinceEpoch;
          return TransactionModel(
            amount: amount,
            type: pattern.transactionType,
            description: description,
            source: source,
            timestamp: now,
            rawText: body,
            packageName: packageName,
            isManual: false,
            createdAt: now,
          );
        }
      } catch (e) {
        // Invalid regex pattern, skip
        continue;
      }
    }

    // No pattern matched
    return null;
  }

  /// Detect source from notification content (looks for bank names, URLs, etc.)
  static String _detectSourceFromContent(String lowerText, String packageName) {
    // Check for bank-specific keywords in the message
    if (lowerText.contains('bank of abyssinia') || 
        lowerText.contains('bankofabyssinia') ||
        lowerText.contains('call 8397')) {
      return 'boa';
    }
    
    if (lowerText.contains('commercial bank of ethiopia') || 
        lowerText.contains('thank you for banking with cbe') ||
        lowerText.contains('apps.cbe.com')) {
      return 'cbe';
    }
    
    if (lowerText.contains('awash bank') || 
        lowerText.contains('awashpay.awashbank.com') ||
        lowerText.contains('contact center 8980')) {
      return 'awash';
    }
    
    if (lowerText.contains('ethio telecom') || 
        lowerText.contains('telebirr') ||
        lowerText.contains('transactioninfo.ethiotelecom')) {
      return 'telebirr';
    }
    
    if (lowerText.contains('dashen bank')) {
      return 'dashen';
    }
    
    return 'unknown';
  }

  /// Extract meaningful description from notification
  static String _extractDescription(
    String title,
    String body,
    String type,
    double amount,
  ) {
    // Try to extract meaningful part from title first
    if (title.isNotEmpty && title.length > 3) {
      // Remove amount from title if present
      String cleanTitle = title.replaceAll(RegExp(r'ETB\s*[\d,]+\.?\d*', caseSensitive: false), '');
      cleanTitle = cleanTitle.replaceAll(RegExp(r'Birr\s*[\d,]+\.?\d*', caseSensitive: false), '');
      cleanTitle = cleanTitle.trim();
      
      if (cleanTitle.isNotEmpty && cleanTitle.length > 5) {
        return _capitalizeFirst(cleanTitle);
      }
    }

    // Try to extract from body
    if (body.isNotEmpty) {
      String cleanBody = body.replaceAll(RegExp(r'ETB\s*[\d,]+\.?\d*', caseSensitive: false), '');
      cleanBody = cleanBody.replaceAll(RegExp(r'Birr\s*[\d,]+\.?\d*', caseSensitive: false), '');
      
      // Try to find sender/recipient patterns
      final fromMatch = RegExp(r'from\s+([A-Za-z\s]+?)(?:\s|$)', caseSensitive: false).firstMatch(cleanBody);
      if (fromMatch != null && type == 'credit') {
        return 'Received from ${_capitalizeFirst(fromMatch.group(1)!.trim())}';
      }
      
      final toMatch = RegExp(r'to\s+([A-Za-z\s]+?)(?:\s|$)', caseSensitive: false).firstMatch(cleanBody);
      if (toMatch != null && type == 'debit') {
        return 'Sent to ${_capitalizeFirst(toMatch.group(1)!.trim())}';
      }
      
      // Get first meaningful sentence
      final sentences = cleanBody.split(RegExp(r'[.!?\n]'));
      for (final sentence in sentences) {
        final trimmed = sentence.trim();
        if (trimmed.length > 10 && trimmed.length < 100) {
          return _capitalizeFirst(trimmed);
        }
      }
    }

    // Fallback to generic description
    return type == 'credit' ? 'Money received' : 'Money sent';
  }

  static String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  /// Validate a regex pattern
  static bool isValidPattern(String pattern) {
    try {
      RegExp(pattern);
      return true;
    } catch (e) {
      return false;
    }
  }
}
