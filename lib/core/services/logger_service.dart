import 'package:weekly_planner/app/config/env.dart';

/// Lightweight structured logger.
///
/// In dev mode: debug, info, and warning messages are printed.
/// In prod mode: only error messages are emitted (to avoid leaking internals).
abstract class AppLogger {
  static void debug(String message, [Object? error, StackTrace? stackTrace]) {
    if (!Env.isDev) return;
    _log('DEBUG', message, error, stackTrace);
  }

  static void info(String message, [Object? error, StackTrace? stackTrace]) {
    if (!Env.isDev) return;
    _log('INFO ', message, error, stackTrace);
  }

  static void warning(String message, [Object? error, StackTrace? stackTrace]) {
    if (!Env.isDev) return;
    _log('WARN ', message, error, stackTrace);
  }

  /// Always logs regardless of environment. Use for unexpected failures.
  static void error(String message, [Object? error, StackTrace? stackTrace]) {
    _log('ERROR', message, error, stackTrace);
  }

  static void _log(
    String level,
    String message,
    Object? error,
    StackTrace? stackTrace,
  ) {
    final timestamp = DateTime.now().toIso8601String();
    // ignore: avoid_print
    print('[$timestamp] [$level] $message');
    if (error != null) {
      // ignore: avoid_print
      print('  error: $error');
    }
    if (stackTrace != null) {
      // ignore: avoid_print
      print('  stack: $stackTrace');
    }
  }
}
