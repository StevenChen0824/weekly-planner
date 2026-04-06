extension DurationX on Duration {
  /// Returns a human-readable string like '2h 30m', '45m', or '3h'.
  String toHoursMinutes() {
    final hours = inHours;
    final mins = inMinutes.remainder(60);
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  /// Rounds this duration to the nearest [minutes]-minute boundary.
  Duration roundToMinutes(int minutes) {
    assert(minutes > 0, 'minutes must be positive');
    final totalMinutes = inMinutes;
    final rounded = (totalMinutes / minutes).round() * minutes;
    return Duration(minutes: rounded);
  }
}
