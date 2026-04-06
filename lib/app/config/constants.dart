abstract class AppConstants {
  /// Minimum duration for a calendar event in minutes.
  static const int minEventDurationMinutes = 60;

  /// Snap interval for drag-create and drag-move operations (in minutes).
  static const int timeSlotSnapMinutes = 60;

  /// Maximum number of weeks to look ahead for recurrence expansion.
  static const int recurrenceExpansionWeeksAhead = 52;

  /// Default category hex colors offered during onboarding.
  static const List<String> defaultCategoryColors = [
    '#4F46E5', // Work — indigo
    '#0891B2', // Study — cyan
    '#16A34A', // Exercise — green
    '#CA8A04', // Life — amber
    '#DB2777', // Social — pink
    '#9CA3AF', // Rest — gray
  ];
}
