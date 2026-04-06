import 'package:weekly_planner/features/auth/domain/entities/app_user.dart';

/// Contract for authentication operations.
/// Implementation lives in data/repositories/auth_repository_impl.dart.
abstract interface class AuthRepository {
  /// Ensures there is a valid session.
  /// - If a session already exists, returns the current [AppUser].
  /// - If not, creates a new anonymous session and returns the new [AppUser].
  /// Throws [AuthException] on failure.
  Future<AppUser> ensureSession();

  /// Stream of auth state changes. Emits null when signed out.
  Stream<AppUser?> watchAuthState();

  /// Signs the current user out and clears the local session.
  Future<void> signOut();
}
