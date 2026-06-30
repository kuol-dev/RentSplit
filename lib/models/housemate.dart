import 'package:hive/hive.dart';

part 'housemate.g.dart';

@HiveType(typeId: 0)
class Housemate extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int colorValue; // stores a Color as an integer

  @HiveField(3)
  String? registrationNumber;

  @HiveField(4)
  String? course;

  Housemate({
    required this.id,
    required this.name,
    required this.colorValue,
    this.registrationNumber,
    this.course,
  });

  bool get isStudent =>
      (registrationNumber?.isNotEmpty ?? false) ||
      (course?.isNotEmpty ?? false);
}
