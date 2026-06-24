import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/transaction_provider.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/services/notification_handler.dart';
import '../../main.dart' show tabNavigationProvider;
import 'widgets/balance_card.dart';
import 'widgets/monthly_summary_row.dart';
import 'widgets/filter_chips.dart';
import 'widgets/transaction_tile.dart';
import '../manual_entry/manual_entry_sheet.dart';
import '../transaction_detail/transaction_detail_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    
    // Set up callback for when new transactions are added
    NotificationHandler.onTransactionAdded = () {
      if (mounted) {
        // Refresh all providers
        ref.invalidate(transactionListProvider);
        ref.invalidate(summaryProvider);
        ref.invalidate(monthlySummaryProvider);
        
        // Show a subtle indicator
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('New transaction detected'),
            duration: Duration(seconds: 2),
            backgroundColor: AppTheme.colorPrimary,
          ),
        );
      }
    };
  }

  @override
  void dispose() {
    NotificationHandler.onTransactionAdded = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionListProvider);
    final summaryAsync = ref.watch(summaryProvider);
    final monthlySummaryAsync = ref.watch(monthlySummaryProvider);

    return Scaffold(
      backgroundColor: AppTheme.colorHeader, // Dark header color at top
      body: Column(
        children: [
          // Header with gradient background
          SafeArea(
            bottom: false,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.colorHeader,
                    AppTheme.colorHeader.withOpacity(0.9),
                  ],
                ),
              ),
              child: Column(
                children: [
                  _buildHeader(context),
                  
                  // Balance Card
                  summaryAsync.when(
                    data: (summary) => BalanceCard(
                      netBalance: summary['netBalance'] ?? 0,
                      totalCredit: summary['totalCredit'] ?? 0,
                      totalDebit: summary['totalDebit'] ?? 0,
                    ),
                    loading: () => const SizedBox(height: 120),
                    error: (_, __) => const SizedBox(height: 120),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Monthly Summary
                  monthlySummaryAsync.when(
                    data: (summary) => MonthlySummaryRow(
                      monthlyIn: summary['totalCredit'] ?? 0,
                      monthlyOut: summary['totalDebit'] ?? 0,
                    ),
                    loading: () => const SizedBox(height: 65),
                    error: (_, __) => const SizedBox(height: 65),
                  ),
                  
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          
          // Content Area
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: AppTheme.colorSurface,
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    
                    // Filter Chips
                    const FilterChips(),
                    
                    const SizedBox(height: 18),
                    
                    // Section Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Transactions',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              // Navigate to history tab using provider
                              ref.read(tabNavigationProvider.notifier).state = 3;
                            },
                            child: const Text(
                              'See all',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.colorPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 14),
                    
                    // Transaction List
                    Expanded(
                      child: transactionsAsync.when(
                        data: (transactions) => _buildTransactionList(transactions),
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Center(
                          child: Text('Error: $error'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const ManualEntrySheet(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getGreeting(),
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'NotifiBooks',
                style: TextStyle(
                  
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              // Show notification access instructions
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Notification Access'),
                  content: const Text(
                    'NotifiBooks automatically captures financial transactions from your bank notifications.\n\n'
                    'To enable this feature:\n'
                    '1. Go to Settings → Notification Access\n'
                    '2. Find "NotifiBooks" in the list\n'
                    '3. Toggle it ON\n\n'
                    'The app will then listen for notifications from Telebirr, CBE, Awash, Dashen, and BOA.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Got it'),
                    ),
                  ],
                ),
              );
            },
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF1e2030),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppTheme.colorPrimary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.colorHeader,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList(List<dynamic> transactions) {
    if (transactions.isEmpty) {
      return SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.colorPrimary.withOpacity(0.2),
                        AppTheme.colorPrimary.withOpacity(0.05),
                      ],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    size: 40,
                    color: AppTheme.colorPrimary,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'No transactions yet',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your transactions will appear here\nautomatically when you receive\nbank notifications',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const ManualEntrySheet(),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Add Transaction',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.colorPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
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
                padding: const EdgeInsets.only(left: 4, top: 10, bottom: 6),
                child: Text(
                  DateFormatter.getDateDivider(transaction.timestamp),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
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
            const SizedBox(height: 2),
          ],
        );
      },
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning 👋';
    } else if (hour < 17) {
      return 'Good afternoon 👋';
    } else {
      return 'Good evening 👋';
    }
  }
}
