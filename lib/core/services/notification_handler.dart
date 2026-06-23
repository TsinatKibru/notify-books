import 'package:flutter/services.dart';
import '../models/transaction_model.dart';
import '../db/transaction_repository.dart';
import '../db/parser_pattern_repository.dart';
import '../parser/notification_parser.dart';

class NotificationHandler {
  static const MethodChannel _channel = MethodChannel('com.misraklabs.notifibooks/notifications');
  static final TransactionRepository _transactionRepo = TransactionRepository();
  static final ParserPatternRepository _patternRepo = ParserPatternRepository();
  
  // Callback for UI refresh
  static Function()? onTransactionAdded;

  static Future<void> initialize() async {
    _channel.setMethodCallHandler(_handleNotification);
  }

  static Future<void> _handleNotification(MethodCall call) async {
    if (call.method == 'onNotification') {
      final args = call.arguments as Map;
      final packageName = args['packageName'] as String? ?? '';
      final title = args['title'] as String? ?? '';
      final body = args['body'] as String? ?? '';

      print('Notification received in Dart: $packageName - $title - $body');

      try {
        // Get active patterns
        final patterns = await _patternRepo.getActivePatterns();

        // Parse the notification
        final transaction = NotificationParser.parse(
          packageName,
          title,
          body,
          patterns,
        );

        if (transaction != null) {
          // Insert into database
          final id = await _transactionRepo.insert(transaction);
          
          if (id > 0) {
            print('Transaction added successfully: ID=$id, Amount=${transaction.amount}');
            
            // Trigger UI refresh callback
            if (onTransactionAdded != null) {
              onTransactionAdded!();
            }
          } else {
            print('Transaction skipped (duplicate detected)');
          }
        } else {
          print('Notification does not contain financial transaction');
        }
      } catch (e) {
        print('Error processing notification: $e');
      }
    }
  }
}
