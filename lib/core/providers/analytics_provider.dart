import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_model.dart';
import '../db/transaction_repository.dart';
import '../utils/date_formatter.dart';

// Selected month provider for analytics
final selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime.now());

// Analytics summary model
class AnalyticsSummary {
  final Map<int, double> weeklyCredits; // Week number -> total credit
  final Map<int, double> weeklyDebits; // Week number -> total debit
  final Map<String, Map<String, double>> sourceBreakdown;
  final double totalCredit;
  final double totalDebit;
  final double netBalance;
  final int totalTransactions;
  final DateTime month; // Selected month for date calculations

  AnalyticsSummary({
    required this.weeklyCredits,
    required this.weeklyDebits,
    required this.sourceBreakdown,
    required this.totalCredit,
    required this.totalDebit,
    required this.netBalance,
    required this.totalTransactions,
    required this.month,
  });
}

// Monthly analytics provider
final monthlyAnalyticsProvider = FutureProvider.family<AnalyticsSummary, DateTime>(
  (ref, month) async {
    final repository = TransactionRepository();
    final transactions = await repository.getByMonth(month);

    // Calculate weekly breakdown
    Map<int, double> weeklyCredits = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    Map<int, double> weeklyDebits = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

    for (final txn in transactions) {
      final date = DateTime.fromMillisecondsSinceEpoch(txn.timestamp);
      final week = DateFormatter.getWeekOfMonth(date);

      if (txn.type == 'credit') {
        weeklyCredits[week] = (weeklyCredits[week] ?? 0) + txn.amount;
      } else {
        weeklyDebits[week] = (weeklyDebits[week] ?? 0) + txn.amount;
      }
    }

    // Calculate source breakdown
    final startTimestamp = DateFormatter.getMonthStart(month);
    final endTimestamp = DateFormatter.getMonthEnd(month);
    final sourceBreakdown = await repository.getSourceBreakdown(
      startTimestamp: startTimestamp,
      endTimestamp: endTimestamp,
    );

    // Calculate totals
    final summary = await repository.getSummary(
      startTimestamp: startTimestamp,
      endTimestamp: endTimestamp,
    );

    return AnalyticsSummary(
      weeklyCredits: weeklyCredits,
      weeklyDebits: weeklyDebits,
      sourceBreakdown: sourceBreakdown,
      totalCredit: summary['totalCredit'] ?? 0,
      totalDebit: summary['totalDebit'] ?? 0,
      netBalance: summary['netBalance'] ?? 0,
      totalTransactions: transactions.length,
      month: month,
    );
  },
);
