import 'package:flutter/material.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.type == 'credit';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusTile),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.colorCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusTile),
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCredit ? AppTheme.creditBackground : AppTheme.debitBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getIcon(),
                color: isCredit ? AppTheme.colorPrimary : AppTheme.colorDebit,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.description,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _getSubtitle(),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _getSourceLabel(),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Amount & Time
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.formatWithSign(transaction.amount, transaction.type),
                  style: TextStyle(
                    color: isCredit ? AppTheme.colorPrimary : AppTheme.colorDebit,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormatter.formatTime(transaction.timestamp),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIcon() {
    if (transaction.isManual) {
      return Icons.edit;
    }
    if (transaction.type == 'credit') {
      return Icons.arrow_downward;
    }
    return Icons.arrow_upward;
  }

  String _getSubtitle() {
    if (transaction.isManual) {
      return 'Manual entry';
    }
    
    switch (transaction.source) {
      case 'telebirr':
        return 'Telebirr transfer';
      case 'cbe':
        return 'CBE mobile transfer';
      case 'awash':
        return 'Awash Bank transfer';
      case 'dashen':
        return 'Dashen Bank transfer';
      case 'boa':
        return 'Bank of Abyssinia';
      case 'sms':
        return 'SMS notification';
      default:
        return 'Transaction';
    }
  }

  String _getSourceLabel() {
    switch (transaction.source) {
      case 'telebirr':
        return 'Telebirr';
      case 'cbe':
        return 'CBE Birr';
      case 'awash':
        return 'Awash Bank';
      case 'dashen':
        return 'Dashen Bank';
      case 'boa':
        return 'Bank of Abyssinia';
      case 'manual':
        return 'Manual';
      default:
        return 'Unknown';
    }
  }
}
