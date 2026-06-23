import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';

class SourceBreakdownTable extends StatelessWidget {
  final Map<String, Map<String, double>> breakdown;

  const SourceBreakdownTable({
    super.key,
    required this.breakdown,
  });

  @override
  Widget build(BuildContext context) {
    if (breakdown.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'No transactions this month',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.colorCard,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.dividerColor, width: 1),
              ),
            ),
            child: const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Source',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Total In',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppTheme.colorPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Total Out',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: AppTheme.colorDebit,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Rows
          ...breakdown.entries.map((entry) => _buildRow(entry)),
        ],
      ),
    );
  }

  Widget _buildRow(MapEntry<String, Map<String, double>> entry) {
    final source = entry.key;
    final credit = entry.value['credit'] ?? 0;
    final debit = entry.value['debit'] ?? 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppTheme.dividerColor, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppTheme.colorSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getSourceIcon(source),
                    size: 16,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _getSourceLabel(source),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              credit > 0 ? CurrencyFormatter.formatPlain(credit) : '—',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.colorPrimary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              debit > 0 ? CurrencyFormatter.formatPlain(debit) : '—',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.colorDebit,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getSourceLabel(String source) {
    switch (source) {
      case 'telebirr':
        return 'Telebirr';
      case 'cbe':
        return 'CBE Birr';
      case 'awash':
        return 'Awash Bank';
      case 'dashen':
        return 'Dashen Bank';
      case 'manual':
        return 'Manual / Cash';
      default:
        return source.toUpperCase();
    }
  }

  IconData _getSourceIcon(String source) {
    switch (source) {
      case 'telebirr':
      case 'cbe':
        return Icons.phone_android;
      case 'awash':
      case 'dashen':
        return Icons.account_balance;
      case 'manual':
        return Icons.edit;
      default:
        return Icons.payment;
    }
  }
}
