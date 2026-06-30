import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/house_provider.dart';
import '../widgets/month_picker.dart';

class SettleScreen extends StatelessWidget {
  const SettleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final settlements = provider.filteredSettlements;
    final fmt = NumberFormat('#,##0.00', 'en_KE');
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settle Up'),
        backgroundColor: scheme.primaryContainer,
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          const MonthPickerBar(),
          const SizedBox(height: 12),
          Expanded(
            child: settlements.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('✅', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 16),
                        const Text(
                          'All settled!',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          provider.housemates.isEmpty
                              ? 'Add housemates to get started'
                              : 'Nobody owes anyone this month',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: settlements.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final s = settlements[i];
                      final from = provider.getHousemate(s['from']);
                      final to = provider.getHousemate(s['to']);

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: from != null
                                      ? Color(from.colorValue)
                                      : Colors.grey,
                                  child: Text(
                                    from?.name[0] ?? '?',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${from?.name ?? 'Unknown'} → ${to?.name ?? 'Unknown'}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        'KES ${fmt.format(s['amount'])}',
                                        style: TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: scheme.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                CircleAvatar(
                                  backgroundColor: to != null
                                      ? Color(to.colorValue)
                                      : Colors.grey,
                                  child: Text(
                                    to?.name[0] ?? '?',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Share button
                            OutlinedButton.icon(
                              onPressed: () => _shareSettlement(
                                context,
                                from?.name,
                                to?.name,
                                s['amount'],
                                fmt,
                              ),
                              icon: const Icon(Icons.share, size: 16),
                              label: const Text('Share payment request'),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(double.infinity, 36),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _shareSettlement(
    BuildContext context,
    String? from,
    String? to,
    double amount,
    NumberFormat fmt,
  ) {
    final msg =
        'Hey ${to ?? 'there'}! ${from ?? 'Someone'} needs to pay you '
        'KES ${fmt.format(amount)} to settle up this month. — via RentSplit';

    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment request',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(msg, style: const TextStyle(fontSize: 14)),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Copy the message above and send via WhatsApp/SMS',
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Got it'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
