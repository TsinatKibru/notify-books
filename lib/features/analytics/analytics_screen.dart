import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/analytics_provider.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/currency_formatter.dart';
import 'widgets/monthly_bar_chart.dart';
import 'widgets/source_breakdown_table.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final analyticsAsync = ref.watch(monthlyAnalyticsProvider(selectedMonth));

    return Scaffold(
      backgroundColor: AppTheme.colorHeader,
      appBar: AppBar(
        title: const Text('Analytics'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Refresh analytics data
              ref.invalidate(monthlyAnalyticsProvider);
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Month Selector
            _buildMonthSelector(context, ref, selectedMonth),
            
            const SizedBox(height: 20),
            
            // Content
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: AppTheme.colorSurface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: analyticsAsync.when(
                  data: (analytics) => _buildContent(analytics),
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

  Widget _buildMonthSelector(BuildContext context, WidgetRef ref, DateTime selectedMonth) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              final newMonth = DateTime(
                selectedMonth.year,
                selectedMonth.month - 1,
              );
              ref.read(selectedMonthProvider.notifier).state = newMonth;
            },
          ),
          Text(
            DateFormatter.formatMonth(selectedMonth),
            style: const TextStyle(
              
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right ),
            onPressed: () {
              final now = DateTime.now();
              final newMonth = DateTime(
                selectedMonth.year,
                selectedMonth.month + 1,
              );
              // Don't go beyond current month
              if (newMonth.isBefore(now) || 
                  (newMonth.year == now.year && newMonth.month == now.month)) {
                ref.read(selectedMonthProvider.notifier).state = newMonth;
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildContent(AnalyticsSummary analytics) {
    // Check if there are any transactions for this month
    final hasTransactions = analytics.totalTransactions > 0;

    if (!hasTransactions) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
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
                  Icons.bar_chart_rounded,
                  size: 50,
                  color: AppTheme.colorPrimary,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'No data for this month',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Analytics will appear here once you\nhave transactions in the selected month',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          
          // Bar Chart
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Weekly Overview',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          MonthlyBarChart(
            weeklyCredits: analytics.weeklyCredits,
            weeklyDebits: analytics.weeklyDebits,
            month: analytics.month,
          ),
          
          const SizedBox(height: 30),
          
          // Source Breakdown
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Source Breakdown',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          SourceBreakdownTable(breakdown: analytics.sourceBreakdown),
          
          const SizedBox(height: 30),
          
          // Net Balance Footer
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: analytics.netBalance >= 0
                  ? AppTheme.colorPrimary.withOpacity(0.1)
                  : AppTheme.colorDebit.withOpacity(0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: analytics.netBalance >= 0
                    ? AppTheme.colorPrimary
                    : AppTheme.colorDebit,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Net Balance',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  CurrencyFormatter.formatWithSign(
                    analytics.netBalance.abs(),
                    analytics.netBalance >= 0 ? 'credit' : 'debit',
                  ),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: analytics.netBalance >= 0
                        ? AppTheme.colorPrimary
                        : AppTheme.colorDebit,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
