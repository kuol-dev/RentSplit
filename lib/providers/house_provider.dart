import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/housemate.dart';
import '../models/expense.dart';
import '../models/category.dart';

class HouseProvider extends ChangeNotifier {
  late Box<Housemate> _housemateBox;
  late Box<Expense> _expenseBox;
  final _uuid = const Uuid();
  // ── Local profile ────────────────────────────────────────
  late Box _profileBox;

  String? get profileName => _profileBox.get('name');
  int get profileColor => _profileBox.get('color', defaultValue: 0xFF6C63FF);
  bool get hasProfile => profileName != null && profileName!.isNotEmpty;

  Future<void> saveProfile(String name, int colorValue) async {
    await _profileBox.put('name', name);
    await _profileBox.put('color', colorValue);
    notifyListeners();
  }

  List<Housemate> get housemates => _housemateBox.values.toList();
  List<Expense> get expenses => _expenseBox.values.toList();

  // ── Initialization ───────────────────────────────────────
  Future<void> init() async {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(HousemateAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ExpenseAdapter());
    }
    _housemateBox = await Hive.openBox<Housemate>('housemates');
    _expenseBox = await Hive.openBox<Expense>('expenses');
    _profileBox = await Hive.openBox('profile');
    notifyListeners();
  }

  // ── Housemates ──────────────────────────────────────────
  void addHousemate(String name, int colorValue) {
    final h = Housemate(id: _uuid.v4(), name: name, colorValue: colorValue);
    _housemateBox.add(h);
    notifyListeners();
  }

  void deleteHousemate(String id) {
    final key = _housemateBox.keys.firstWhere(
      (k) => _housemateBox.get(k)?.id == id,
      orElse: () => null,
    );
    if (key != null) _housemateBox.delete(key);
    notifyListeners();
  }

  // ── Expenses ─────────────────────────────────────────────
  void addExpense({
    required String payerId,
    required double amount,
    required ExpenseCategory category,
    required String description,
    required List<String> splitBetween,
  }) {
    final e = Expense(
      id: _uuid.v4(),
      payerId: payerId,
      amount: amount,
      category: category.name,
      description: description,
      date: DateTime.now(),
      splitBetween: splitBetween,
    );
    _expenseBox.add(e);
    notifyListeners();
  }

  void deleteExpense(String id) {
    final key = _expenseBox.keys.firstWhere(
      (k) => _expenseBox.get(k)?.id == id,
      orElse: () => null,
    );
    if (key != null) _expenseBox.delete(key);
    notifyListeners();
  }

  // ── Balance calculation ──────────────────────────────────
  // Returns a map of housemateId -> net balance
  // Positive = they are owed money, Negative = they owe money
  Map<String, double> get balances {
    final Map<String, double> bal = {};
    for (final h in housemates) bal[h.id] = 0.0;

    for (final expense in expenses) {
      final share = expense.amount / expense.splitBetween.length;
      // payer gets credited the full amount
      bal[expense.payerId] = (bal[expense.payerId] ?? 0) + expense.amount;
      // everyone in the split gets debited their share
      for (final id in expense.splitBetween) {
        bal[id] = (bal[id] ?? 0) - share;
      }
    }
    return bal;
  }

  // ── Settle-up algorithm ──────────────────────────────────
  // Returns the minimum list of payments to zero all balances
  List<Map<String, dynamic>> get settlements {
    final bal = Map<String, double>.from(balances);
    final List<Map<String, dynamic>> result = [];

    while (true) {
      // find biggest creditor and biggest debtor
      final creditor = bal.entries
          .where((e) => e.value > 0.01)
          .fold<MapEntry<String, double>?>(
            null,
            (prev, e) => prev == null || e.value > prev.value ? e : prev,
          );
      final debtor = bal.entries
          .where((e) => e.value < -0.01)
          .fold<MapEntry<String, double>?>(
            null,
            (prev, e) => prev == null || e.value < prev.value ? e : prev,
          );

      if (creditor == null || debtor == null) break;

      final amount = creditor.value < -debtor.value
          ? creditor.value
          : -debtor.value;

      result.add({
        'from': debtor.key,
        'to': creditor.key,
        'amount': double.parse(amount.toStringAsFixed(2)),
      });

      bal[creditor.key] = creditor.value - amount;
      bal[debtor.key] = debtor.value + amount;
    }

    return result;
  }

  // ── Helpers ──────────────────────────────────────────────
  Housemate? getHousemate(String id) {
    try {
      return housemates.firstWhere((h) => h.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Month filtering ──────────────────────────────────────
  DateTime _selectedMonth = DateTime.now();

  DateTime get selectedMonth => _selectedMonth;

  void setMonth(DateTime month) {
    _selectedMonth = month;
    notifyListeners();
  }

  List<Expense> get filteredExpenses {
    return expenses
        .where(
          (e) =>
              e.date.year == _selectedMonth.year &&
              e.date.month == _selectedMonth.month,
        )
        .toList();
  }

  double filteredTotal() =>
      filteredExpenses.fold(0, (sum, e) => sum + e.amount);

  Map<String, double> get filteredBalances {
    final Map<String, double> bal = {};
    for (final h in housemates) bal[h.id] = 0.0;

    for (final expense in filteredExpenses) {
      final share = expense.amount / expense.splitBetween.length;
      bal[expense.payerId] = (bal[expense.payerId] ?? 0) + expense.amount;
      for (final id in expense.splitBetween) {
        bal[id] = (bal[id] ?? 0) - share;
      }
    }
    return bal;
  }

  List<Map<String, dynamic>> get filteredSettlements {
    final bal = Map<String, double>.from(filteredBalances);
    final List<Map<String, dynamic>> result = [];

    while (true) {
      final creditor = bal.entries
          .where((e) => e.value > 0.01)
          .fold<MapEntry<String, double>?>(
            null,
            (prev, e) => prev == null || e.value > prev.value ? e : prev,
          );
      final debtor = bal.entries
          .where((e) => e.value < -0.01)
          .fold<MapEntry<String, double>?>(
            null,
            (prev, e) => prev == null || e.value < prev.value ? e : prev,
          );

      if (creditor == null || debtor == null) break;

      final amount = creditor.value < -debtor.value
          ? creditor.value
          : -debtor.value;

      result.add({
        'from': debtor.key,
        'to': creditor.key,
        'amount': double.parse(amount.toStringAsFixed(2)),
      });

      bal[creditor.key] = creditor.value - amount;
      bal[debtor.key] = debtor.value + amount;
    }

    return result;
  }

  // ── Available months (for the picker) ───────────────────
  List<DateTime> get availableMonths {
    final Set<String> seen = {};
    final List<DateTime> months = [];
    for (final e in expenses) {
      final key = '${e.date.year}-${e.date.month}';
      if (!seen.contains(key)) {
        seen.add(key);
        months.add(DateTime(e.date.year, e.date.month));
      }
    }
    months.sort((a, b) => b.compareTo(a));
    return months;
  }

  double totalSpent() => expenses.fold(0, (sum, e) => sum + e.amount);
}
