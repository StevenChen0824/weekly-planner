import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weekly_planner/app/router/app_router.dart';
import 'package:weekly_planner/app/theme/app_theme.dart';
import 'package:weekly_planner/core/widgets/error_view.dart';
import 'package:weekly_planner/core/widgets/loading_view.dart';
import 'package:weekly_planner/features/auth/application/providers/auth_providers.dart';

/// Auth Gate — root widget of the application.
///
/// Watches [currentUserProvider] and renders:
/// - [LoadingView]  while the session is being established.
/// - [ErrorView]    if authentication fails (tapping retry re-triggers the provider).
/// - [MaterialApp.router]  once the session is confirmed.
///
/// This is the PRIMARY auth boundary. The GoRouter provides a secondary guard
/// via its redirect callback for session-expiry edge cases.
class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(currentUserProvider);

    return authState.when(
      loading: () => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LoadingView(),
      ),
      error: (error, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ErrorView(
          message: 'Failed to initialise session.\n$error',
          onRetry: () => ref.invalidate(currentUserProvider),
        ),
      ),
      data: (_) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Weekly Planner',
        theme: AppTheme.light,
        routerConfig: ref.watch(appRouterProvider),
      ),
    );
  }
}
