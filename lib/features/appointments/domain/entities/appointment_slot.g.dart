// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_slot.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppointmentSlotAdapter extends TypeAdapter<AppointmentSlot> {
  @override
  final int typeId = 3;

  @override
  AppointmentSlot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppointmentSlot(
      id: fields[0] as String,
      title: fields[1] as String,
      start: fields[2] as DateTime,
      end: fields[3] as DateTime,
      isBooked: fields[4] as bool,
      categoryId: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AppointmentSlot obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.start)
      ..writeByte(3)
      ..write(obj.end)
      ..writeByte(4)
      ..write(obj.isBooked)
      ..writeByte(5)
      ..write(obj.categoryId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentSlotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
