import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/transaction_provider.dart';

class FilterChips extends ConsumerWidget {
  const FilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFilter = ref.watch(activeFilterProvider);

    final filters = [
      {'label': 'All', 'value': 'all'},
      {'label': 'Credits', 'value': 'credit'},
      {'label': 'Debits', 'value': 'debit'},
      {'label': 'Telebirr', 'value': 'telebirr'},
      {'label': 'CBE', 'value': 'cbe'},
      {'label': 'Awash', 'value': 'awash'},
      {'label': 'Dashen', 'value': 'dashen'},
      {'label': 'BOA', 'value': 'boa'},
      {'label': 'Manual', 'value': 'manual'},
    ];

    return SizedBox(
      height: 36,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isActive = activeFilter == filter['value'];

          return GestureDetector(
            onTap: () {
              ref.read(activeFilterProvider.notifier).state = filter['value'] as String;
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isActive ? AppTheme.colorPrimary : AppTheme.colorCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusChip),
                border: Border.all(
                  color: isActive ? AppTheme.colorPrimary : AppTheme.dividerColor,
                  width: 0.5,
                ),
              ),
              child: Center(
                child: Text(
                  filter['label'] as String,
                  style: TextStyle(
                    fontSize: 12,
                    color: isActive ? Colors.white : AppTheme.textSecondary,
                    fontWeight: isActive ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
