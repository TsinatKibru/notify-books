import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/utils/csv_exporter.dart';
import '../../core/utils/date_formatter.dart';
import '../home/widgets/transaction_tile.dart';
import '../transaction_detail/transaction_detail_sheet.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionListProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final activeFilter = ref.watch(activeFilterProvider);
    final typeFilter = ref.watch(activeTypeFilterProvider);
    final startDate = ref.watch(startDateProvider);
    final endDate = ref.watch(endDateProvider);

    return Scaffold(
      backgroundColor: AppTheme.colorHeader,
      appBar: AppBar(
        title: const Text('History'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            onPressed: () => _exportTransactions(transactionsAsync),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 10),
            
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child:TextField(
  controller: _searchController,
  style: const TextStyle(color: AppTheme.textPrimary),
  decoration: InputDecoration(
    hintText: 'Search transactions...',
    hintStyle: const TextStyle(color: AppTheme.textSecondary),
    prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
    suffixIcon: searchQuery.isNotEmpty
        ? IconButton(
            icon: const Icon(Icons.clear, color: AppTheme.textSecondary),
            onPressed: () {
              _searchController.clear();
              ref.read(searchQueryProvider.notifier).state = '';
            },
          )
        : null,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppTheme.dividerColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppTheme.dividerColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppTheme.colorPrimary, width: 1.5),
    ),
  ),
  onChanged: (value) {
    ref.read(searchQueryProvider.notifier).state = value;
  },
),
            ),
            
            const SizedBox(height: 16),
            
            // Filters Row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  // Date Range
                  _buildFilterChip(
                    label: _getDateRangeLabel(startDate, endDate),
                    icon: Icons.calendar_today,
                    onTap: () => _showDateRangePicker(context),
                    isActive: startDate != null || endDate != null,
                  ),
                  const SizedBox(width: 8),
                  
                  // Type Filter
                  _buildFilterChip(
                    label: _getTypeLabel(typeFilter),
                    icon: Icons.swap_vert,
                    onTap: () => _showTypeFilter(context),
                    isActive: typeFilter != 'all',
                  ),
                  const SizedBox(width: 8),
                  
                  // Source Filter
                  _buildFilterChip(
                    label: _getSourceLabel(activeFilter),
                    icon: Icons.account_balance_wallet,
                    onTap: () => _showSourceFilter(context),
                    isActive: activeFilter != 'all',
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Transaction List
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.colorSurface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: transactionsAsync.when(
                  data: (transactions) => _buildTransactionList(transactions),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Text('Error: $error'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip({
  required String label,
  required IconData icon,
  required VoidCallback onTap,
  required bool isActive,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isActive ? AppTheme.colorPrimary : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isActive ? AppTheme.colorPrimary : AppTheme.dividerColor,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isActive ? Colors.white : AppTheme.textSecondary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : AppTheme.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isActive) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () {
                // Clear the specific filter
                if (label.contains('-') || label == 'Date Range') {
                  // Clear date range
                  ref.read(startDateProvider.notifier).state = null;
                  ref.read(endDateProvider.notifier).state = null;
                } else if (label.contains('Credits') || label.contains('Debits')) {
                  // Clear type filter
                  ref.read(activeTypeFilterProvider.notifier).state = 'all';
                } else if (label != 'All Sources' && label != 'All Types') {
                  // Clear source filter
                  ref.read(activeFilterProvider.notifier).state = 'all';
                }
              },
              child: Icon(
                Icons.close,
                size: 14,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
  Widget _buildTransactionList(List<dynamic> transactions) {
    if (transactions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: AppTheme.textSecondary),
            SizedBox(height: 16),
            Text(
              'No transactions found',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        final showDateDivider = index == 0 ||
            !DateFormatter.isSameDay(
              transaction.timestamp,
              transactions[index - 1].timestamp,
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDateDivider) ...[
              Padding(
                padding: const EdgeInsets.only(left: 4, top: 10, bottom: 8),
                child: Text(
                  DateFormatter.getDateDivider(transaction.timestamp),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
            TransactionTile(
              transaction: transaction,
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => TransactionDetailSheet(transaction: transaction),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Future<void> _showDateRangePicker(BuildContext context) async {
    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: ref.read(startDateProvider) != null && ref.read(endDateProvider) != null
          ? DateTimeRange(
              start: ref.read(startDateProvider)!,
              end: ref.read(endDateProvider)!,
            )
          : null,
    );

    if (result != null) {
      // Set start date to beginning of the day
      final startOfDay = DateTime(result.start.year, result.start.month, result.start.day, 0, 0, 0);
      
      // Set end date to end of the day (23:59:59.999)
      final endOfDay = DateTime(result.end.year, result.end.month, result.end.day, 23, 59, 59, 999);
      
      ref.read(startDateProvider.notifier).state = startOfDay;
      ref.read(endDateProvider.notifier).state = endOfDay;
    }
  }

  Future<void> _showTypeFilter(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Type'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _dialogOption('All Transactions', 'all'),
            _dialogOption('Credits Only', 'credit'),
            _dialogOption('Debits Only', 'debit'),
          ],
        ),
      ),
    );

    if (result != null) {
      ref.read(activeTypeFilterProvider.notifier).state = result;
    }
  }

  Future<void> _showSourceFilter(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Source'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogOption('All Sources', 'all'),
              _dialogOption('Telebirr', 'telebirr'),
              _dialogOption('CBE Birr', 'cbe'),
              _dialogOption('Awash Bank', 'awash'),
              _dialogOption('Dashen Bank', 'dashen'),
              _dialogOption('Bank of Abyssinia', 'boa'),
              _dialogOption('Manual', 'manual'),
            ],
          ),
        ),
      ),
    );

    if (result != null) {
      ref.read(activeFilterProvider.notifier).state = result;
    }
  }

  Widget _dialogOption(String label, String value) {
    return ListTile(
      title: Text(label),
      onTap: () => Navigator.pop(context, value),
    );
  }

  String _getDateRangeLabel(DateTime? start, DateTime? end) {
    if (start == null && end == null) return 'Date Range';
    if (start != null && end != null) {
      return '${DateFormatter.formatDayMonth(start.millisecondsSinceEpoch)} - ${DateFormatter.formatDayMonth(end.millisecondsSinceEpoch)}';
    }
    return 'Date Range';
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'credit':
        return 'Credits';
      case 'debit':
        return 'Debits';
      default:
        return 'All Types';
    }
  }

  String _getSourceLabel(String source) {
    switch (source) {
      case 'telebirr':
        return 'Telebirr';
      case 'cbe':
        return 'CBE Birr';
      case 'awash':
        return 'Awash';
      case 'dashen':
        return 'Dashen';
      case 'boa':
        return 'BOA';
      case 'manual':
        return 'Manual';
      default:
        return 'All Sources';
    }
  }

  Future<void> _exportTransactions(AsyncValue transactionsAsync) async {
    transactionsAsync.when(
      data: (transactions) async {
        if (transactions.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No transactions to export')),
          );
          return;
        }

        try {
          await CsvExporter.exportTransactions(transactions);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Transactions exported successfully'),
                backgroundColor: AppTheme.colorPrimary,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Export failed: $e'),
                backgroundColor: AppTheme.colorDebit,
              ),
            );
          }
        }
      },
      loading: () {},
      error: (_, __) {},
    );
  }
}
