import 'package:hive/hive.dart';

part 'app_user.g.dart';

@HiveType(typeId: 0)
enum UserRole {
  @HiveField(0)
  client,
  @HiveField(1)
  admin,
  @HiveField(2)
  doctor,
  @HiveField(3)
  consultant,
}

@HiveType(typeId: 1)
class AppUser {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String name;
  @HiveField(3)
  final UserRole role;
  @HiveField(4)
  final String? groupId; // Support for multi-admin isolation

  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.role = UserRole.client,
    this.groupId,
  });

  bool get isAdmin => role == UserRole.admin;
  bool get isDoctor => role == UserRole.doctor;
  bool get isConsultant => role == UserRole.consultant;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'name': name,
        'role': role.name,
        'groupId': groupId,
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'],
        email: json['email'],
        name: json['name'],
        role: UserRole.values.byName(json['role'] ?? 'client'),
        groupId: json['groupId'],
      );
}


