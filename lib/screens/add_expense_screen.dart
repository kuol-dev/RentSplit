import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/house_provider.dart';
import '../models/category.dart';
import '../models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.electricity;
  String? _payerId;
  List<String> _splitBetween = [];

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    if (expense != null) {
      _category = ExpenseCategoryExt.fromString(expense.category);
      _payerId = expense.payerId;
      _splitBetween = List<String>.from(expense.splitBetween);
      _amountController.text = expense.amount.toStringAsFixed(2);
      _descController.text = expense.description;
    }
  }

  void _submit() {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      _showError('Enter a valid amount');
      return;
    }
    if (_payerId == null) {
      _showError('Select who paid');
      return;
    }
    if (_splitBetween.isEmpty) {
      _showError('Select who splits this bill');
      return;
    }

    final description = _descController.text.trim().isEmpty
        ? _category.label
        : _descController.text.trim();

    if (widget.expense == null) {
      context.read<HouseProvider>().addExpense(
        payerId: _payerId!,
        amount: amount,
        category: _category,
        description: description,
        splitBetween: _splitBetween,
      );
    } else {
      context.read<HouseProvider>().updateExpense(
        id: widget.expense!.id,
        payerId: _payerId,
        amount: amount,
        category: _category,
        description: description,
        splitBetween: _splitBetween,
      );
    }

    Navigator.pop(context);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final housemates = context.watch<HouseProvider>().housemates;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add Expense' : 'Edit Expense'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ExpenseCategory.values.map((cat) {
                final selected = _category == cat;
                return ChoiceChip(
                  label: Text('${cat.icon} ${cat.label}'),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = cat),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Amount
            const Text(
              'Amount (KES)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: '0.00',
                prefixText: 'KES ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // Description
            const Text(
              'Description (optional)',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(
                hintText: 'e.g. March electricity tokens',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // Who paid
            const Text(
              'Who paid?',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            housemates.isEmpty
                ? const Text(
                    'Add housemates first',
                    style: TextStyle(color: Colors.grey),
                  )
                : Wrap(
                    spacing: 8,
                    children: housemates.map((h) {
                      final selected = _payerId == h.id;
                      return ChoiceChip(
                        avatar: CircleAvatar(
                          backgroundColor: Color(h.colorValue),
                          child: Text(
                            h.name[0],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        label: Text(h.name),
                        selected: selected,
                        onSelected: (_) => setState(() => _payerId = h.id),
                      );
                    }).toList(),
                  ),
            const SizedBox(height: 20),

            // Split between
            const Text(
              'Split between',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => setState(
                () => _splitBetween = housemates.map((h) => h.id).toList(),
              ),
              child: const Text('Select all'),
            ),
            Wrap(
              spacing: 8,
              children: housemates.map((h) {
                final selected = _splitBetween.contains(h.id);
                return FilterChip(
                  avatar: CircleAvatar(
                    backgroundColor: Color(h.colorValue),
                    child: Text(
                      h.name[0],
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                  label: Text(h.name),
                  selected: selected,
                  onSelected: (val) => setState(() {
                    if (val) {
                      _splitBetween.add(h.id);
                    } else {
                      _splitBetween.remove(h.id);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Submit
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  widget.expense == null ? 'Save Expense' : 'Update Expense',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
