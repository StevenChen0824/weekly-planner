/// DateTimeX — domain-safe DateTime utilities.
///
/// Rules:
/// - All methods operate on the local DateTime value passed in.
/// - Callers are responsible for UTC ↔ local conversion before/after use.
/// - Never call DateTime.now() here — pass it in from the service layer.
extension DateTimeX on DateTime {
  /// Returns midnight (00:00:00.000) on the same calendar day.
  DateTime get startOfDay => DateTime(year, month, day);

  /// Returns 23:59:59.999 on the same calendar day.
  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  /// Returns true if [other] falls on the same calendar date (ignores time).
  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Returns the [startOfDay] of the first day of the week containing this date.
  ///
  /// [weekStartsOn]: 0 = Sunday, 1 = Monday (default, ISO 8601).
  ///
  /// Dart's [DateTime.weekday]: Mon=1, Tue=2, ..., Sat=6, Sun=7.
  DateTime startOfWeek({int weekStartsOn = 1}) {
    assert(weekStartsOn == 0 || weekStartsOn == 1, 'weekStartsOn must be 0 (Sun) or 1 (Mon)');
    final int daysToSubtract;
    if (weekStartsOn == 1) {
      // Monday-based: Mon=0 offset, Tue=1, ..., Sun=6
      daysToSubtract = weekday - 1;
    } else {
      // Sunday-based: Sun=0 offset, Mon=1, ..., Sat=6
      // Dart: Sun=7, so map 7→0 and 1..6→1..6
      daysToSubtract = weekday == 7 ? 0 : weekday;
    }
    return subtract(Duration(days: daysToSubtract)).startOfDay;
  }

  /// Returns the [endOfDay] of the last day of the week containing this date.
  ///
  /// [weekStartsOn]: 0 = Sunday, 1 = Monday (default).
  DateTime endOfWeek({int weekStartsOn = 1}) {
    return startOfWeek(weekStartsOn: weekStartsOn)
        .add(const Duration(days: 6))
        .endOfDay;
  }

  /// Snaps this time to the nearest [minutes]-minute boundary.
  ///
  /// Example: DateTime(2024,3,15,14,25).snapTo() → DateTime(2024,3,15,14,00)
  ///          DateTime(2024,3,15,14,35).snapTo() → DateTime(2024,3,15,15,00)
  ///
  /// If the snapped value would exceed 23:59, it is clamped to 23:00.
  DateTime snapTo({int minutes = 60}) {
    assert(minutes > 0, 'minutes must be positive');
    final totalMinutes = hour * 60 + minute;
    final snappedMinutes = (totalMinutes / minutes).round() * minutes;
    // Clamp to valid day range (23:59 max)
    final clampedHour = (snappedMinutes ~/ 60).clamp(0, 23);
    final clampedMinute = clampedHour == 23 ? 0 : snappedMinutes % 60;
    return DateTime(year, month, day, clampedHour, clampedMinute);
  }
}
