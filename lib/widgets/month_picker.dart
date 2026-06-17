import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/house_provider.dart';

class MonthPickerBar extends StatelessWidget {
  const MonthPickerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final months   = provider.availableMonths;
    final selected = provider.selectedMonth;
    final fmt      = DateFormat('MMM yyyy');

    if (months.isEmpty) return const SizedBox.shrink();

    // make sure current selected month is in the list
    final allMonths = [
      DateTime(DateTime.now().year, DateTime.now().month),
      ...months,
    ].toSet().toList()..sort((a, b) => b.compareTo(a));

    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: allMonths.length,
        itemBuilder: (_, i) {
          final month      = allMonths[i];
          final isSelected = month.year == selected.year &&
              month.month == selected.month;
          return GestureDetector(
            onTap: () => provider.setMonth(month),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                fmt.format(month),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}