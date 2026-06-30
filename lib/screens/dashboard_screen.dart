import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/house_provider.dart';
import '../models/category.dart';
import '../widgets/expense_card.dart';
import '../widgets/month_picker.dart';
import 'profile_screen.dart';
import 'setup_screen.dart';
import 'add_expense_screen.dart';
import 'api_records_screen.dart';
import 'reports_screen.dart';
import 'student_registration_screen.dart';
import 'settle_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final expenses = provider
        .searchFilteredExpenses(_searchQuery)
        .reversed
        .toList();
    final fmt = NumberFormat('#,##0.00', 'en_KE');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RentSplit',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Consumer<HouseProvider>(
            builder: (_, provider, __) => GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(provider.profileColor),
                  child: Text(
                    provider.profileName?.isNotEmpty == true
                        ? provider.profileName![0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.cloud_outlined),
            tooltip: 'API Records',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ApiRecordsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.school),
            tooltip: 'Students',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StudentRegistrationScreen(),
              ),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'reports') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsScreen()),
                );
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'reports', child: Text('Reports')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.people_outline),
            tooltip: 'Housemates',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SetupScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: 'Settle Up',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettleScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search expenses, categories, payer...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() {
                          _searchQuery = '';
                          _searchController.clear();
                        }),
                      ),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
          ),
          const SizedBox(height: 12),
          const MonthPickerBar(),
          const SizedBox(height: 8),
          Expanded(
            child: expenses.isEmpty
                ? _emptyState(context, provider)
                : CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: _summaryCard(context, provider, fmt),
                      ),
                      SliverToBoxAdapter(
                        child: _categoryBreakdown(context, provider, fmt),
                      ),
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: Text(
                            'Expenses',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildBuilderDelegate((_, i) {
                          final e = expenses[i];
                          final payer = provider.getHousemate(e.payerId);
                          return ExpenseCard(
                            expense: e,
                            payer: payer,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddExpenseScreen(expense: e),
                              ),
                            ),
                            onDelete: () =>
                                _confirmDelete(context, provider, e.id),
                          );
                        }, childCount: expenses.length),
                      ),
                      const SliverToBoxAdapter(child: SizedBox(height: 100)),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add expense'),
      ),
    );
  }

  Widget _summaryCard(
    BuildContext context,
    HouseProvider provider,
    NumberFormat fmt,
  ) {
    final balances = provider.filteredBalances;
    final housemates = provider.housemates;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [scheme.primary, scheme.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total this month',
            style: TextStyle(
              color: scheme.onPrimary.withOpacity(0.8),
              fontSize: 13,
            ),
          ),
          Text(
            'KES ${fmt.format(provider.filteredTotal())}',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: scheme.onPrimary,
            ),
          ),
          if (housemates.isNotEmpty) ...[
            const SizedBox(height: 16),
            ...housemates.map((h) {
              final bal = balances[h.id] ?? 0;
              final isPositive = bal >= 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: Color(h.colorValue).withOpacity(0.9),
                      child: Text(
                        h.name[0],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        h.name,
                        style: TextStyle(color: scheme.onPrimary),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isPositive
                            ? Colors.green.withOpacity(0.25)
                            : Colors.red.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPositive
                            ? '+ KES ${fmt.format(bal)}'
                            : '- KES ${fmt.format(bal.abs())}',
                        style: TextStyle(
                          color: isPositive
                              ? Colors.greenAccent.shade100
                              : Colors.redAccent.shade100,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _categoryBreakdown(
    BuildContext context,
    HouseProvider provider,
    NumberFormat fmt,
  ) {
    final Map<String, double> totals = {};
    for (final e in provider.filteredExpenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    if (totals.isEmpty) return const SizedBox.shrink();

    final total = totals.values.fold(0.0, (a, b) => a + b);
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'By category',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          ...totals.entries.map((entry) {
            final cat = ExpenseCategoryExt.fromString(entry.key);
            final pct = entry.value / total;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Text(cat.icon, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              cat.label,
                              style: const TextStyle(fontSize: 13),
                            ),
                            Text(
                              'KES ${fmt.format(entry.value)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: pct,
                            minHeight: 6,
                            backgroundColor: scheme.surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              scheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context, HouseProvider provider) {
    final hasHousemates = provider.housemates.isNotEmpty;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            hasHousemates ? '📋' : '🏠',
            style: const TextStyle(fontSize: 72),
          ),
          const SizedBox(height: 16),
          Text(
            hasHousemates ? 'No expenses this month' : 'Welcome to RentSplit',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            hasHousemates
                ? 'Tap the button below to log a bill'
                : 'Start by adding your housemates',
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 32),
          if (!hasHousemates)
            FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SetupScreen()),
              ),
              icon: const Icon(Icons.people_outline),
              label: const Text('Set up your house'),
            ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, HouseProvider provider, String id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete expense?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              provider.deleteExpense(id);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
