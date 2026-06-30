enum ExpenseCategory { electricity, wifi, water, rent, groceries, other }

extension ExpenseCategoryExt on ExpenseCategory {
  String get label {
    switch (this) {
      case ExpenseCategory.electricity:
        return 'Electricity';
      case ExpenseCategory.wifi:
        return 'Wi-Fi';
      case ExpenseCategory.water:
        return 'Water';
      case ExpenseCategory.rent:
        return 'Rent';
      case ExpenseCategory.groceries:
        return 'Groceries';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  String get icon {
    switch (this) {
      case ExpenseCategory.electricity:
        return '⚡';
      case ExpenseCategory.wifi:
        return '📶';
      case ExpenseCategory.water:
        return '💧';
      case ExpenseCategory.rent:
        return '🏠';
      case ExpenseCategory.groceries:
        return '🛒';
      case ExpenseCategory.other:
        return '📋';
    }
  }

  static ExpenseCategory fromString(String value) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ExpenseCategory.other,
    );
  }
}
