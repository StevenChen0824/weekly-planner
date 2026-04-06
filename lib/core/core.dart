// Core — shared utilities, error types, extensions, services, and widgets.
// Import this barrel to access all core layer exports.

export 'package:weekly_planner/core/error/app_exception.dart';
export 'package:weekly_planner/core/error/failure.dart';
export 'package:weekly_planner/core/extensions/datetime_extensions.dart';
export 'package:weekly_planner/core/extensions/duration_extensions.dart';
export 'package:weekly_planner/core/services/logger_service.dart';
// NOTE: supabase_service.dart is intentionally NOT re-exported here.
// Only lib/features/*/data/ files may import it directly.
export 'package:weekly_planner/core/utils/color_utils.dart';
export 'package:weekly_planner/core/widgets/error_view.dart';
export 'package:weekly_planner/core/widgets/loading_view.dart';
