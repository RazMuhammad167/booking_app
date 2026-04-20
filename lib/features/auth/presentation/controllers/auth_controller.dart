import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:booking_app/core/errors/app_exception.dart';
import 'package:booking_app/features/auth/data/providers/auth_repository_provider.dart';
import 'package:booking_app/features/auth/domain/repositories/auth_repository.dart';

class AuthFormState {
  final bool isLoading;
  final String? error;

  const AuthFormState({
    this.isLoading = false,
    this.error,
  });

  AuthFormState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return AuthFormState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() {
    _repository = ref.read(authRepositoryProvider);
    return const AuthFormState();
  }

  late final AuthRepository _repository;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.signIn(email: email, password: password);
      state = const AuthFormState();
    } on AppException catch (e) {
      state = AuthFormState(error: e.message);
    } catch (_) {
      state = const AuthFormState(error: 'Login failed. Please try again.');
    }
  }

  Future<void> signup({
    required String name,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.signUp(email: email, password: password, name: name);
      state = const AuthFormState();
    } on AppException catch (e) {
      state = AuthFormState(error: e.message);
    } catch (_) {
      state = const AuthFormState(error: 'Sign up failed. Please try again.');
    }
  }

  void clearError() {
    state = const AuthFormState();
  }

  Future<void> signOut() async {
    await _repository.signOut();
  }
}
