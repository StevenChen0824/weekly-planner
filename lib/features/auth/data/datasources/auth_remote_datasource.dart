import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import 'package:weekly_planner/core/error/app_exception.dart';
import 'package:weekly_planner/core/services/supabase_service.dart';
import 'package:weekly_planner/features/auth/domain/entities/app_user.dart';

/// Raw Supabase auth operations.
/// Only this class (and SupabaseService) may import supabase_flutter.
class AuthRemoteDatasource {
  /// Returns the current user if a session exists, otherwise creates an
  /// anonymous session via Supabase and returns the newly created user.
  ///
  /// Profile creation is handled automatically by the Supabase DB trigger
  /// `handle_new_user()` — this method does NOT upsert into `profiles`.
  Future<AppUser> ensureAnonymousSession() async {
    try {
      final currentUser = SupabaseService.client.auth.currentUser;
      if (currentUser != null) {
        return _mapUser(currentUser);
      }

      // No session — sign in anonymously.
      final response = await SupabaseService.client.auth.signInAnonymously();
      final user = response.user;
      if (user == null) {
        throw const AuthException(
          message: 'signInAnonymously returned null user.',
        );
      }
      return _mapUser(user);
    } on supa.AuthException catch (e) {
      throw AuthException(
        message: e.message,
        code: e.statusCode?.toString(),
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw AuthException(message: 'Authentication failed: $e');
    }
  }

  /// Stream of auth state changes from Supabase.
  Stream<AppUser?> watchAuthState() {
    return SupabaseService.client.auth.onAuthStateChange.map((event) {
      final user = event.session?.user;
      return user != null ? _mapUser(user) : null;
    });
  }

  /// Signs out the current user.
  Future<void> signOut() async {
    try {
      await SupabaseService.client.auth.signOut();
    } on supa.AuthException catch (e) {
      throw AuthException(message: e.message, code: e.statusCode?.toString());
    }
  }

  AppUser _mapUser(supa.User user) => AppUser(
        id: user.id,
        isAnonymous: user.isAnonymous,
        email: user.email,
        displayName: user.userMetadata?['display_name'] as String?,
      );
}
