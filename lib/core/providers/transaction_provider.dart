import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction_model.dart';
import '../db/transaction_repository.dart';
import '../utils/date_formatter.dart';

// Repository provider
final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository();
});

// Active filter provider
final activeFilterProvider = StateProvider<String>((ref) => 'all');

// Active type filter provider
final activeTypeFilterProvider = StateProvider<String>((ref) => 'all');

// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Date range providers
final startDateProvider = StateProvider<DateTime?>((ref) => null);
final endDateProvider = StateProvider<DateTime?>((ref) => null);

// Transaction list provider with filters
final transactionListProvider = FutureProvider<List<TransactionModel>>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final sourceFilter = ref.watch(activeFilterProvider);
  final typeFilter = ref.watch(activeTypeFilterProvider);
  final searchQuery = ref.watch(searchQueryProvider);
  final startDate = ref.watch(startDateProvider);
  final endDate = ref.watch(endDateProvider);

  return repository.getAll(
    sourceFilter: sourceFilter == 'all' ? null : sourceFilter,
    typeFilter: typeFilter == 'all' ? null : typeFilter,
    searchQuery: searchQuery.isEmpty ? null : searchQuery,
    startTimestamp: startDate?.millisecondsSinceEpoch,
    endTimestamp: endDate?.millisecondsSinceEpoch,
  );
});

// Summary provider
final summaryProvider = FutureProvider<Map<String, double>>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final startDate = ref.watch(startDateProvider);
  final endDate = ref.watch(endDateProvider);

  return repository.getSummary(
    startTimestamp: startDate?.millisecondsSinceEpoch,
    endTimestamp: endDate?.millisecondsSinceEpoch,
  );
});

// Monthly summary provider
final monthlySummaryProvider = FutureProvider<Map<String, double>>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  final startTimestamp = DateFormatter.getMonthStart(now);
  final endTimestamp = DateFormatter.getMonthEnd(now);

  return repository.getSummary(
    startTimestamp: startTimestamp,
    endTimestamp: endTimestamp,
  );
});

// Source breakdown provider
final sourceBreakdownProvider = FutureProvider<Map<String, Map<String, double>>>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  final startDate = ref.watch(startDateProvider);
  final endDate = ref.watch(endDateProvider);

  return repository.getSourceBreakdown(
    startTimestamp: startDate?.millisecondsSinceEpoch,
    endTimestamp: endDate?.millisecondsSinceEpoch,
  );
});

// Transaction count provider
final transactionCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.getCount();
});

// Refresh provider - increment to trigger refresh
final refreshTriggerProvider = StateProvider<int>((ref) => 0);

// Helper to refresh all data
void refreshTransactions(WidgetRef ref) {
  ref.read(refreshTriggerProvider.notifier).state++;
  ref.invalidate(transactionListProvider);
  ref.invalidate(summaryProvider);
  ref.invalidate(monthlySummaryProvider);
  ref.invalidate(sourceBreakdownProvider);
  ref.invalidate(transactionCountProvider);
}
