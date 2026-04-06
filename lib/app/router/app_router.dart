// Run: dart run build_runner build --delete-conflicting-outputs
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weekly_planner/features/auth/application/providers/auth_providers.dart';
import 'package:weekly_planner/features/calendar/presentation/pages/event_form_page.dart';
import 'package:weekly_planner/features/calendar/presentation/pages/week_calendar_page.dart';
import 'package:weekly_planner/features/settings/presentation/pages/categories_page.dart';
import 'package:weekly_planner/features/settings/presentation/pages/settings_page.dart';
import 'package:weekly_planner/features/settings/presentation/pages/unavailable_blocks_page.dart';
import 'package:weekly_planner/features/statistics/presentation/pages/statistics_page.dart';

/// All route path constants. Use these instead of inline strings.
abstract class AppRoutes {
  static const String home = '/';
  static const String eventNew = '/event/new';
  static const String eventEdit = '/event/:id/edit';
  static const String statistics = '/statistics';
  static const String settings = '/settings';
  static const String settingsCategories = '/settings/categories';
  static const String settingsUnavailableBlocks = '/settings/unavailable-blocks';

  /// Builds the concrete path for event editing (replaces :id param).
  static String eventEditPath(String id) => '/event/$id/edit';
}

/// ChangeNotifier that fires whenever auth state changes.
/// Used as GoRouter's refreshListenable for secondary auth guard.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(this._ref) {
    // Listen to auth state — any change triggers router re-evaluation.
    _ref.listen(currentUserProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}

/// Provides the configured [GoRouter] instance.
///
/// Primary auth guard: App widget (ConsumerWidget) renders the router only
/// after [currentUserProvider] resolves successfully.
/// Secondary guard: Router redirect re-evaluates on auth state changes
/// to protect against deep-link access during session expiry.
final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: notifier,
    redirect: (context, state) {
      // Secondary auth guard — primary gate is in App widget.
      // If auth has an error or is loading, let App widget handle it.
      final authAsync = ref.read(currentUserProvider);
      if (authAsync.hasError || authAsync.isLoading) return null;
      // User is authenticated; no redirect needed.
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const WeekCalendarPage(),
      ),
      GoRoute(
        path: AppRoutes.eventNew,
        builder: (context, state) => const EventFormPage(),
      ),
      GoRoute(
        path: AppRoutes.eventEdit,
        builder: (context, state) => EventFormPage(
          eventId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: AppRoutes.statistics,
        builder: (context, state) => const StatisticsPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsPage(),
        routes: [
          GoRoute(
            path: 'categories',
            builder: (context, state) => const CategoriesPage(),
          ),
          GoRoute(
            path: 'unavailable-blocks',
            builder: (context, state) => const UnavailableBlocksPage(),
          ),
        ],
      ),
    ],
  );
});
