// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_booking.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppointmentBookingAdapter extends TypeAdapter<AppointmentBooking> {
  @override
  final int typeId = 2;

  @override
  AppointmentBooking read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppointmentBooking(
      id: fields[0] as String,
      slotId: fields[1] as String,
      slotTitle: fields[2] as String,
      slotStart: fields[3] as DateTime,
      userId: fields[4] as String,
      userName: fields[5] as String,
      bookedAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, AppointmentBooking obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.slotId)
      ..writeByte(2)
      ..write(obj.slotTitle)
      ..writeByte(3)
      ..write(obj.slotStart)
      ..writeByte(4)
      ..write(obj.userId)
      ..writeByte(5)
      ..write(obj.userName)
      ..writeByte(6)
      ..write(obj.bookedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentBookingAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
