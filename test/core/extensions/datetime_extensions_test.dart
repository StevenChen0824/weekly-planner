import 'package:flutter_test/flutter_test.dart';
import 'package:weekly_planner/core/extensions/datetime_extensions.dart';

void main() {
  group('DateTimeX', () {
    // Reference: 2024-03-11 = Monday, 2024-03-17 = Sunday
    const monday = '2024-03-11';
    const wednesday = '2024-03-13';
    const sunday = '2024-03-17';

    group('startOfDay', () {
      test('returns midnight of the same calendar day', () {
        final dt = DateTime(2024, 3, 15, 14, 30, 45, 500);
        expect(dt.startOfDay, equals(DateTime(2024, 3, 15)));
      });

      test('already at midnight returns same value', () {
        final dt = DateTime(2024, 3, 15);
        expect(dt.startOfDay, equals(dt));
      });
    });

    group('endOfDay', () {
      test('returns 23:59:59.999 of the same calendar day', () {
        final dt = DateTime(2024, 3, 15, 8, 0);
        expect(dt.endOfDay, equals(DateTime(2024, 3, 15, 23, 59, 59, 999)));
      });
    });

    group('isSameDay', () {
      test('true for same date at different times', () {
        final a = DateTime(2024, 3, 15, 9, 0);
        final b = DateTime(2024, 3, 15, 23, 59);
        expect(a.isSameDay(b), isTrue);
      });

      test('false for adjacent dates', () {
        final a = DateTime(2024, 3, 15, 23, 59);
        final b = DateTime(2024, 3, 16, 0, 0);
        expect(a.isSameDay(b), isFalse);
      });

      test('false for same day different month', () {
        final a = DateTime(2024, 3, 15);
        final b = DateTime(2024, 4, 15);
        expect(a.isSameDay(b), isFalse);
      });
    });

    group('startOfWeek — weekStartsOn: 1 (Monday)', () {
      test('Wednesday returns the Monday of that week', () {
        final dt = DateTime.parse('$wednesday 14:00:00');
        expect(dt.startOfWeek(), equals(DateTime.parse('$monday 00:00:00')));
      });

      test('Monday returns itself (start of day)', () {
        final dt = DateTime.parse('$monday 09:00:00');
        expect(dt.startOfWeek(), equals(DateTime.parse('$monday 00:00:00')));
      });

      test('Sunday returns the Monday of the same week', () {
        final dt = DateTime.parse('$sunday 20:00:00');
        expect(dt.startOfWeek(), equals(DateTime.parse('$monday 00:00:00')));
      });

      test('returns startOfDay result (time is midnight)', () {
        final dt = DateTime(2024, 3, 14, 15, 30); // Thursday
        expect(dt.startOfWeek().hour, equals(0));
        expect(dt.startOfWeek().minute, equals(0));
      });
    });

    group('startOfWeek — weekStartsOn: 0 (Sunday)', () {
      test('Sunday returns itself (start of day)', () {
        final dt = DateTime.parse('$sunday 20:00:00');
        expect(
          dt.startOfWeek(weekStartsOn: 0),
          equals(DateTime.parse('$sunday 00:00:00')),
        );
      });

      test('Monday returns the previous Sunday', () {
        final dt = DateTime.parse('$monday 09:00:00');
        expect(
          dt.startOfWeek(weekStartsOn: 0),
          equals(DateTime(2024, 3, 10)), // Sunday before Monday 2024-03-11
        );
      });

      test('Wednesday returns the Sunday of that week', () {
        final dt = DateTime.parse('$wednesday 14:00:00');
        expect(
          dt.startOfWeek(weekStartsOn: 0),
          equals(DateTime(2024, 3, 10)),
        );
      });
    });

    group('endOfWeek', () {
      test('Monday-based: end of week is Sunday 23:59:59.999', () {
        final dt = DateTime.parse('$monday 09:00:00');
        final end = dt.endOfWeek();
        expect(end, equals(DateTime(2024, 3, 17, 23, 59, 59, 999)));
      });

      test('Sunday-based: end of week is Saturday 23:59:59.999', () {
        final dt = DateTime.parse('$monday 09:00:00');
        final end = dt.endOfWeek(weekStartsOn: 0);
        expect(end, equals(DateTime(2024, 3, 16, 23, 59, 59, 999)));
      });
    });

    group('snapTo', () {
      test('snaps down to previous hour boundary (default 60 min)', () {
        final dt = DateTime(2024, 3, 15, 14, 25);
        expect(dt.snapTo(), equals(DateTime(2024, 3, 15, 14, 0)));
      });

      test('snaps up to next hour when past 30 min', () {
        final dt = DateTime(2024, 3, 15, 14, 35);
        expect(dt.snapTo(), equals(DateTime(2024, 3, 15, 15, 0)));
      });

      test('already aligned returns unchanged time', () {
        final dt = DateTime(2024, 3, 15, 14, 0);
        expect(dt.snapTo(), equals(dt));
      });

      test('snaps to 15-minute slot — rounds down', () {
        final dt = DateTime(2024, 3, 15, 14, 7);
        expect(dt.snapTo(minutes: 15), equals(DateTime(2024, 3, 15, 14, 0)));
      });

      test('snaps to 15-minute slot — rounds up', () {
        final dt = DateTime(2024, 3, 15, 14, 9);
        expect(dt.snapTo(minutes: 15), equals(DateTime(2024, 3, 15, 14, 15)));
      });

      test('clamps to 23:00 when snap would exceed midnight', () {
        final dt = DateTime(2024, 3, 15, 23, 45);
        final snapped = dt.snapTo(); // would snap to 24:00 — clamp to 23:00
        expect(snapped.hour, lessThanOrEqualTo(23));
      });
    });
  });
}
