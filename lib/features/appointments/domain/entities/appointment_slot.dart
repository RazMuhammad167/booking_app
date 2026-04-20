import 'package:hive/hive.dart';

part 'appointment_slot.g.dart';

@HiveType(typeId: 3)
class AppointmentSlot {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String title;
  @HiveField(2)
  final DateTime start;
  @HiveField(3)
  final DateTime end;
  @HiveField(4)
  final bool isBooked;
  @HiveField(5)
  final String categoryId; // 'doctor' or 'consultant'

  const AppointmentSlot({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.isBooked = false,
    this.categoryId = 'doctor',
  });

  AppointmentSlot copyWith({
    String? id,
    String? title,
    DateTime? start,
    DateTime? end,
    bool? isBooked,
    String? categoryId,
  }) {
    return AppointmentSlot(
      id: id ?? this.id,
      title: title ?? this.title,
      start: start ?? this.start,
      end: end ?? this.end,
      isBooked: isBooked ?? this.isBooked,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'isBooked': isBooked,
        'categoryId': categoryId,
      };

  factory AppointmentSlot.fromJson(Map<String, dynamic> json) =>
      AppointmentSlot(
        id: json['id'],
        title: json['title'],
        start: DateTime.parse(json['start']),
        end: DateTime.parse(json['end']),
        isBooked: json['isBooked'] ?? false,
        categoryId: json['categoryId'] ?? 'doctor',
      );
}


