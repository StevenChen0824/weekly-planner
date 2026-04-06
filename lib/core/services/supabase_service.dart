// ARCHITECTURE NOTE: Only files inside lib/features/*/data/ and
// lib/core/services/ may import this file. Presentation and domain
// layers must never depend on SupabaseService directly.
import 'package:supabase_flutter/supabase_flutter.dart' as supa;
import 'package:weekly_planner/app/config/env.dart';
import 'package:weekly_planner/core/error/app_exception.dart';

/// Single access point for the Supabase client.
///
/// All datasources obtain the client through this class — never via
/// `Supabase.instance.client` directly — to keep the dependency boundary clear.
abstract class SupabaseService {
  static supa.SupabaseClient get client => supa.Supabase.instance.client;

  /// Returns the authenticated user's UUID from the current session.
  /// Throws [AuthException] if there is no active session.
  static String get currentUserId {
    final user = client.auth.currentUser;
    if (user == null) {
      throw const AuthException(message: 'No active session. User is not authenticated.');
    }
    return user.id;
  }

  static bool get isAuthenticated => client.auth.currentUser != null;

  static bool get isAnonymous => client.auth.currentUser?.isAnonymous ?? false;
}

/// Initialises the Supabase SDK. Call once in [main] before [runApp].
Future<void> initSupabase() async {
  await supa.Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabaseAnonKey,
    authOptions: const supa.FlutterAuthClientOptions(
      authFlowType: supa.AuthFlowType.pkce,
    ),
  );
}
