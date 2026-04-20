import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:booking_app/core/errors/app_exception.dart';
import 'package:booking_app/features/auth/domain/entities/app_user.dart';
import 'package:booking_app/features/auth/domain/repositories/auth_repository.dart';

/// Implementation of [AuthRepository] using [Hive] for high-performance indexing.
/// This version supports multi-admin / multi-tenant isolation via groupId.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl();

  final _authController = StreamController<AppUser?>.broadcast();

  // Box names
  static const String _kUsersBox = 'users_db';
  static const String _kSessionBox = 'auth_session';
  
  static const _defaultAdminEmails = ['admin@bookingapp.test'];

  Future<Box<AppUser>> get _users => Hive.openBox<AppUser>(_kUsersBox);
  Future<Box<AppUser>> get _session => Hive.openBox<AppUser>(_kSessionBox);

  @override
  Stream<AppUser?> authStateChanges() {
    _emitCurrentSession();
    return _authController.stream;
  }

  Future<void> _emitCurrentSession() async {
    final session = await _session;
    final current = session.get('current_user');
    _authController.add(current);
  }

  UserRole _getRoleForEmail(String email) {
    if (_defaultAdminEmails.contains(email.toLowerCase())) {
      return UserRole.admin;
    }
    return UserRole.client;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    final users = await _users;
    final user = users.values.firstWhere(
      (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
      orElse: () {
        if (_defaultAdminEmails.contains(email.toLowerCase())) {
          return AppUser(
            id: 'admin_id',
            email: email.toLowerCase(),
            name: 'System Admin',
            role: UserRole.admin,
            groupId: 'global_admin',
          );
        }
        throw AppException('User not found. Please sign up first.');
      },
    );

    final session = await _session;
    await session.put('current_user', user);
    _authController.add(user);
    return user;
  }

  @override
  Future<AppUser> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final users = await _users;
    if (users.values.any((u) => u.email.toLowerCase() == email.trim().toLowerCase())) {
      throw AppException('An account already exists with this email.');
    }

    final newUser = AppUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email.trim().toLowerCase(),
      name: name.trim(),
      role: _getRoleForEmail(email.trim()),
      groupId: 'group_${DateTime.now().millisecondsSinceEpoch}', // Unique group for new admin or user segment
    );

    await users.put(newUser.id, newUser);
    final session = await _session;
    await session.put('current_user', newUser);
    _authController.add(newUser);
    return newUser;
  }

  @override
  Future<void> signOut() async {
    final session = await _session;
    await session.delete('current_user');
    _authController.add(null);
  }

  @override
  Future<List<AppUser>> fetchAllUsers() async {
    final users = await _users;
    return users.values.toList();
  }

  @override
  Future<void> updateUserRole(String userId, UserRole role) async {
    final users = await _users;
    final user = users.get(userId);
    if (user != null) {
      final updatedUser = AppUser(
        id: user.id,
        email: user.email,
        name: user.name,
        role: role,
        groupId: user.groupId,
      );
      await users.put(userId, updatedUser);
      
      final session = await _session;
      final current = session.get('current_user');
      if (current?.id == userId) {
        await session.put('current_user', updatedUser);
        _authController.add(updatedUser);
      }
    }
  }
}


