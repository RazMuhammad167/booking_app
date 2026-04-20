import '../entities/app_user.dart';

/// Abstract definition for authentication operations.
abstract class AuthRepository {
  /// Stream that emits the current user state whenever auth status changes.
  Stream<AppUser?> authStateChanges();

  /// Registers a new user with standard credentials.
  Future<AppUser> signUp({
    required String email,
    required String password,
    required String name,
  });

  /// Authenticates an existing user.
  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  /// Terminates the current session.
  Future<void> signOut();

  /// Retrieves all registered users (available for Admin only).
  Future<List<AppUser>> fetchAllUsers();

  /// Updates the role of a user to Admin or Client.
  Future<void> updateUserRole(String userId, UserRole role);
}
