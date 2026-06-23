import 'dart:async';
import 'dart:ui';
import 'package:flutter/widgets.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../db/transaction_repository.dart';
import '../db/parser_pattern_repository.dart';
import '../parser/notification_parser.dart';

@pragma('vm:entry-point')
class BackgroundServiceManager {
  @pragma('vm:entry-point')
  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    await service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true, // Auto-start to listen for notifications
        isForegroundMode: true,
        notificationChannelId: 'notifibooks_bg_service',
        initialNotificationTitle: 'NotifiBooks',
        initialNotificationContent: 'Listening for transactions',
        foregroundServiceNotificationId: 888,
        foregroundServiceTypes: [AndroidForegroundType.dataSync],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
    );

    // Start service
    service.startService();
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();
    return true;
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    final transactionRepo = TransactionRepository();
    final patternRepo = ParserPatternRepository();

    // Listen for notification events from native side
    service.on('notification').listen((event) async {
      if (event == null) return;

      final packageName = event['packageName'] as String? ?? '';
      final title = event['title'] as String? ?? '';
      final body = event['body'] as String? ?? '';

      try {
        // Get active patterns
        final patterns = await patternRepo.getActivePatterns();

        // Parse the notification
        final transaction = NotificationParser.parse(
          packageName,
          title,
          body,
          patterns,
        );

        if (transaction != null) {
          // Insert into database
          final id = await transactionRepo.insert(transaction);
          
          if (id > 0) {
            // Successfully inserted
            service.invoke('transaction_added', {
              'id': id,
              'amount': transaction.amount,
              'type': transaction.type,
            });
          }
        }
      } catch (e) {
        // Log error (in production, you might want to save to a debug table)
        print('Error parsing notification: $e');
      }
    });

    // Send periodic heartbeat
    Timer.periodic(const Duration(minutes: 1), (timer) {
      service.invoke('heartbeat', {
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
    });

    // Listen for stop command
    service.on('stop').listen((event) {
      service.stopSelf();
    });
  }

  static Future<void> stopService() async {
    final service = FlutterBackgroundService();
    service.invoke('stop');
  }

  static Future<bool> isServiceRunning() async {
    final service = FlutterBackgroundService();
    return await service.isRunning();
  }
}
