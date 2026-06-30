import 'package:hive/hive.dart';

part 'expense.g.dart';

@HiveType(typeId: 1)
class Expense extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String payerId; // which housemate paid

  @HiveField(2)
  double amount;

  @HiveField(3)
  String category; // 'electricity', 'wifi', etc.

  @HiveField(4)
  String description;

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  List<String> splitBetween; // list of housemate IDs sharing this bill

  Expense({
    required this.id,
    required this.payerId,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.splitBetween,
  });
}
