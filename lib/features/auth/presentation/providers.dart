import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booking_app/features/auth/data/providers/auth_repository_provider.dart';
import 'package:booking_app/features/auth/domain/entities/app_user.dart';

import 'controllers/auth_controller.dart';

final authProvider = StreamProvider<AppUser?>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authStateChanges();
});

final allUsersProvider = FutureProvider<List<AppUser>>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.fetchAllUsers();
});

final authControllerProvider =
    NotifierProvider<AuthController, AuthFormState>(AuthController.new);
