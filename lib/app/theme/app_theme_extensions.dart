import 'dart:ui';

import 'package:flutter/material.dart';

/// ThemeExtension for week grid layout constants.
/// Access via: Theme.of(context).extension<CalendarTheme>() ?? const CalendarTheme()
/// Or use the convenience getter: CalendarTheme.of(context)
@immutable
class CalendarTheme extends ThemeExtension<CalendarTheme> {
  const CalendarTheme({
    this.hourRowHeight = 60.0,
    this.timeAxisWidth = 52.0,
    this.dayColumnMinWidth = 48.0,
    this.eventMinHeight = 28.0,
  });

  /// Height in logical pixels for a single hour row in the week grid.
  final double hourRowHeight;

  /// Width of the time axis column (left side labels).
  final double timeAxisWidth;

  /// Minimum width for each day column.
  final double dayColumnMinWidth;

  /// Minimum rendered height for an event block.
  final double eventMinHeight;

  /// Convenience accessor — falls back to default values if extension not set.
  static CalendarTheme of(BuildContext context) =>
      Theme.of(context).extension<CalendarTheme>() ?? const CalendarTheme();

  @override
  CalendarTheme copyWith({
    double? hourRowHeight,
    double? timeAxisWidth,
    double? dayColumnMinWidth,
    double? eventMinHeight,
  }) {
    return CalendarTheme(
      hourRowHeight: hourRowHeight ?? this.hourRowHeight,
      timeAxisWidth: timeAxisWidth ?? this.timeAxisWidth,
      dayColumnMinWidth: dayColumnMinWidth ?? this.dayColumnMinWidth,
      eventMinHeight: eventMinHeight ?? this.eventMinHeight,
    );
  }

  @override
  CalendarTheme lerp(CalendarTheme? other, double t) {
    if (other == null) return this;
    return CalendarTheme(
      hourRowHeight: lerpDouble(hourRowHeight, other.hourRowHeight, t) ?? hourRowHeight,
      timeAxisWidth: lerpDouble(timeAxisWidth, other.timeAxisWidth, t) ?? timeAxisWidth,
      dayColumnMinWidth:
          lerpDouble(dayColumnMinWidth, other.dayColumnMinWidth, t) ?? dayColumnMinWidth,
      eventMinHeight: lerpDouble(eventMinHeight, other.eventMinHeight, t) ?? eventMinHeight,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalendarTheme &&
        other.hourRowHeight == hourRowHeight &&
        other.timeAxisWidth == timeAxisWidth &&
        other.dayColumnMinWidth == dayColumnMinWidth &&
        other.eventMinHeight == eventMinHeight;
  }

  @override
  int get hashCode => Object.hash(
        hourRowHeight,
        timeAxisWidth,
        dayColumnMinWidth,
        eventMinHeight,
      );
}
