/// Environment variable abstraction.
/// Values are injected at build time via --dart-define:
///   flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
///
/// NOTE (Web security): These values are compiled into the JavaScript bundle
/// and are visible in the browser. The Supabase anon key is designed to be
/// public — security is enforced by Row Level Security policies on the server.
abstract class Env {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String environment = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'dev',
  );

  static bool get isDev => environment == 'dev';
  static bool get isProd => environment == 'prod';

  /// Call once at app startup. Throws [StateError] if required vars are missing.
  static void validate() {
    final missing = <String>[];
    if (supabaseUrl.isEmpty) missing.add('SUPABASE_URL');
    if (supabaseAnonKey.isEmpty) missing.add('SUPABASE_ANON_KEY');

    if (missing.isNotEmpty) {
      throw StateError(
        'Missing required environment variables: ${missing.join(', ')}\n'
        'Pass them via --dart-define. See docs/development/SETUP.md for details.',
      );
    }
  }
}
