// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'housemate.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HousemateAdapter extends TypeAdapter<Housemate> {
  @override
  final int typeId = 0;

  @override
  Housemate read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Housemate(
      id: fields[0] as String,
      name: fields[1] as String,
      colorValue: fields[2] as int,
      registrationNumber: fields[3] as String?,
      course: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Housemate obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.colorValue)
      ..writeByte(3)
      ..write(obj.registrationNumber)
      ..writeByte(4)
      ..write(obj.course);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HousemateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
