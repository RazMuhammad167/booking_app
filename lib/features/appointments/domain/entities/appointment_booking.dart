import 'package:hive/hive.dart';

part 'appointment_booking.g.dart';

@HiveType(typeId: 2)
class AppointmentBooking {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String slotId;
  @HiveField(2)
  final String slotTitle;
  @HiveField(3)
  final DateTime slotStart;
  @HiveField(4)
  final String userId;
  @HiveField(5)
  final String userName;
  @HiveField(6)
  final DateTime bookedAt;

  const AppointmentBooking({
    required this.id,
    required this.slotId,
    required this.slotTitle,
    required this.slotStart,
    required this.userId,
    required this.userName,
    required this.bookedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'slotId': slotId,
        'slotTitle': slotTitle,
        'slotStart': slotStart.toIso8601String(),
        'userId': userId,
        'userName': userName,
        'bookedAt': bookedAt.toIso8601String(),
      };

  factory AppointmentBooking.fromJson(Map<String, dynamic> json) =>
      AppointmentBooking(
        id: json['id'],
        slotId: json['slotId'],
        slotTitle: json['slotTitle'],
        slotStart: DateTime.parse(json['slotStart']),
        userId: json['userId'],
        userName: json['userName'],
        bookedAt: DateTime.parse(json['bookedAt']),
      );
}


