import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';

class MonthlyBarChart extends StatelessWidget {
  final Map<int, double> weeklyCredits;
  final Map<int, double> weeklyDebits;

  const MonthlyBarChart({
    super.key,
    required this.weeklyCredits,
    required this.weeklyDebits,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      padding: const EdgeInsets.all(16),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: _getMaxY(),
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => Colors.black87,
              tooltipPadding: const EdgeInsets.all(8),
              tooltipMargin: 8,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final week = group.x.toInt() + 1;
                final isCredit = rodIndex == 0;
                final label = isCredit ? 'Income' : 'Expense';
                return BarTooltipItem(
                  'Week $week\n$label\nETB ${rod.toY.toStringAsFixed(0)}',
                  const TextStyle( fontSize: 12),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'W${value.toInt() + 1}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    _formatAmount(value),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  );
                },
              ),
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _getMaxY() > 0 ? _getMaxY() / 4 : 1,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.dividerColor,
                strokeWidth: 1,
              );
            },
          ),
          borderData: FlBorderData(show: false),
          barGroups: _buildBarGroups(),
        ),
      ),
    );
  }

  List<BarChartGroupData> _buildBarGroups() {
    return List.generate(4, (index) {
      final week = index + 1;
      final credit = weeklyCredits[week] ?? 0;
      final debit = weeklyDebits[week] ?? 0;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: credit,
            color: AppTheme.colorPrimary,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
          BarChartRodData(
            toY: debit,
            color: AppTheme.colorDebit,
            width: 12,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });
  }

  double _getMaxY() {
    double max = 0;
    for (final value in weeklyCredits.values) {
      if (value > max) max = value;
    }
    for (final value in weeklyDebits.values) {
      if (value > max) max = value;
    }
    // Ensure minimum maxY to avoid zero
    if (max == 0) return 100;
    return max * 1.2; // Add 20% padding
  }

  String _formatAmount(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }
}
