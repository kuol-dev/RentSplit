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

  Housemate({
    required this.id,
    required this.name,
    required this.colorValue,
  });
}