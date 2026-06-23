import '../models/transaction_model.dart';
import '../db/transaction_repository.dart';

class SeedData {
  static Future<void> addSampleTransactions() async {
    final repository = TransactionRepository();
    final now = DateTime.now();

    // Check if there are already transactions
    final count = await repository.getCount();
    if (count > 0) {
      print('Database already has $count transactions. Skipping seed.');
      return;
    }

    final sampleTransactions = [
      // Today
      TransactionModel(
        amount: 500.00,
        type: 'credit',
        description: 'Received from Abebe',
        source: 'telebirr',
        timestamp: now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
        rawText: 'You received ETB 500.00 from Abebe',
        packageName: 'com.ethiotelecom.telebirr',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      TransactionModel(
        amount: 1200.00,
        type: 'debit',
        description: 'Sent to Tigist',
        source: 'cbe',
        timestamp: now.subtract(const Duration(hours: 6)).millisecondsSinceEpoch,
        rawText: 'You sent ETB 1200.00 to Tigist',
        packageName: 'com.cbe.mobilebanking',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      
      // Yesterday
      TransactionModel(
        amount: 18000.00,
        type: 'credit',
        description: 'Salary credited',
        source: 'awash',
        timestamp: now.subtract(const Duration(days: 1, hours: 10)).millisecondsSinceEpoch,
        rawText: 'Your account has been credited with Birr 18000.00',
        packageName: 'com.awashbank.mobilebanking',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      TransactionModel(
        amount: 320.00,
        type: 'debit',
        description: 'Purchase at Shoa Supermarket',
        source: 'cbe',
        timestamp: now.subtract(const Duration(days: 1, hours: 6)).millisecondsSinceEpoch,
        rawText: 'ETB 320.00 debited for POS transaction',
        packageName: 'com.cbe.mobilebanking',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      TransactionModel(
        amount: 5000.00,
        type: 'credit',
        description: 'Client payment',
        source: 'telebirr',
        timestamp: now.subtract(const Duration(days: 1, hours: 13)).millisecondsSinceEpoch,
        rawText: 'You received ETB 5000.00 from client',
        packageName: 'com.ethiotelecom.telebirr',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      
      // 3 days ago
      TransactionModel(
        amount: 850.00,
        type: 'debit',
        description: 'Electricity bill payment',
        source: 'manual',
        timestamp: now.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
        isManual: true,
        createdAt: now.millisecondsSinceEpoch,
      ),
      TransactionModel(
        amount: 2500.00,
        type: 'credit',
        description: 'Freelance payment',
        source: 'telebirr',
        timestamp: now.subtract(const Duration(days: 3, hours: 5)).millisecondsSinceEpoch,
        rawText: 'You received ETB 2500.00',
        packageName: 'com.ethiotelecom.telebirr',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      
      // 5 days ago
      TransactionModel(
        amount: 450.00,
        type: 'debit',
        description: 'Restaurant payment',
        source: 'manual',
        timestamp: now.subtract(const Duration(days: 5, hours: 8)).millisecondsSinceEpoch,
        isManual: true,
        createdAt: now.millisecondsSinceEpoch,
      ),
      TransactionModel(
        amount: 12000.00,
        type: 'credit',
        description: 'Project payment',
        source: 'awash',
        timestamp: now.subtract(const Duration(days: 5, hours: 14)).millisecondsSinceEpoch,
        rawText: 'Account credited with Birr 12000.00',
        packageName: 'com.awashbank.mobilebanking',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      
      // Last week
      TransactionModel(
        amount: 1500.00,
        type: 'debit',
        description: 'Rent payment',
        source: 'cbe',
        timestamp: now.subtract(const Duration(days: 7)).millisecondsSinceEpoch,
        rawText: 'ETB 1500.00 debited',
        packageName: 'com.cbe.mobilebanking',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      TransactionModel(
        amount: 3200.00,
        type: 'credit',
        description: 'Consulting fee',
        source: 'telebirr',
        timestamp: now.subtract(const Duration(days: 8)).millisecondsSinceEpoch,
        rawText: 'You received ETB 3200.00',
        packageName: 'com.ethiotelecom.telebirr',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      
      // 2 weeks ago
      TransactionModel(
        amount: 25000.00,
        type: 'credit',
        description: 'Monthly salary',
        source: 'awash',
        timestamp: now.subtract(const Duration(days: 15)).millisecondsSinceEpoch,
        rawText: 'Salary credit Birr 25000.00',
        packageName: 'com.awashbank.mobilebanking',
        isManual: false,
        createdAt: now.millisecondsSinceEpoch,
      ),
      TransactionModel(
        amount: 800.00,
        type: 'debit',
        description: 'Grocery shopping',
        source: 'manual',
        timestamp: now.subtract(const Duration(days: 14)).millisecondsSinceEpoch,
        isManual: true,
        createdAt: now.millisecondsSinceEpoch,
      ),
    ];

    // Insert all transactions
    for (final transaction in sampleTransactions) {
      await repository.insert(transaction);
    }

    print('Successfully added ${sampleTransactions.length} sample transactions!');
  }
}
