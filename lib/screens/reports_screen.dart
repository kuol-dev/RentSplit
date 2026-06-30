import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/house_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final fmt = NumberFormat('#,##0.00', 'en_KE');
    final expenses = provider.expenses;
    final totalsByCategory = <String, double>{};
    for (final e in expenses) {
      totalsByCategory[e.category] =
          (totalsByCategory[e.category] ?? 0) + e.amount;
    }

    final topCategories = totalsByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Summary',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _reportTile(
              'Total registered students',
              provider.students.length.toString(),
            ),
            const SizedBox(height: 12),
            _reportTile(
              'Total housemates',
              provider.housemates.length.toString(),
            ),
            const SizedBox(height: 12),
            _reportTile('Total expenses', expenses.length.toString()),
            const SizedBox(height: 12),
            _reportTile(
              'Total spent',
              'KES ${fmt.format(provider.totalSpent())}',
            ),
            const SizedBox(height: 12),
            _reportTile(
              'This month total',
              'KES ${fmt.format(provider.filteredTotal())}',
            ),
            const SizedBox(height: 24),
            const Text(
              'Top categories',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (topCategories.isEmpty)
              const Text(
                'No expense categories yet.',
                style: TextStyle(color: Colors.grey),
              )
            else
              ...topCategories.take(4).map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      Text(
                        'KES ${fmt.format(entry.value)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }).toList(),
            const Spacer(),
            const Text(
              'Advice',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Use the Reports screen to monitor spending and student registration counts. Refresh the dashboard to keep figures current.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportTile(String title, String value) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(title, style: const TextStyle(fontSize: 15))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
