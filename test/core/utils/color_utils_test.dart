import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weekly_planner/core/utils/color_utils.dart';

void main() {
  group('ColorUtils', () {
    group('fromHex', () {
      test('parses 6-digit hex with leading hash', () {
        expect(ColorUtils.fromHex('#FF0000'), equals(const Color(0xFFFF0000)));
      });

      test('parses 6-digit hex without hash', () {
        expect(ColorUtils.fromHex('FF0000'), equals(const Color(0xFFFF0000)));
      });

      test('parses 8-digit hex (alpha + RGB)', () {
        expect(ColorUtils.fromHex('80FF0000'), equals(const Color(0x80FF0000)));
      });

      test('parses lowercase hex correctly', () {
        expect(ColorUtils.fromHex('#4f46e5'), equals(const Color(0xFF4F46E5)));
      });

      test('parses all-zero black', () {
        expect(ColorUtils.fromHex('#000000'), equals(const Color(0xFF000000)));
      });

      test('parses all-F white', () {
        expect(ColorUtils.fromHex('#FFFFFF'), equals(const Color(0xFFFFFFFF)));
      });

      test('throws ArgumentError for 3-digit hex', () {
        expect(() => ColorUtils.fromHex('#FFF'), throwsArgumentError);
      });

      test('throws ArgumentError for empty string', () {
        expect(() => ColorUtils.fromHex(''), throwsArgumentError);
      });

      test('throws ArgumentError for invalid characters', () {
        expect(() => ColorUtils.fromHex('#GGGGGG'), throwsA(anything));
      });
    });

    group('toHex', () {
      test('returns uppercase 6-digit hex with hash for red', () {
        expect(ColorUtils.toHex(const Color(0xFFFF0000)), equals('#FF0000'));
      });

      test('pads single-digit components with zeros', () {
        expect(ColorUtils.toHex(const Color(0xFF000000)), equals('#000000'));
      });

      test('returns correct hex for primary brand color', () {
        expect(ColorUtils.toHex(const Color(0xFF4F46E5)), equals('#4F46E5'));
      });

      test('round-trips with fromHex', () {
        const original = Color(0xFF10B981);
        expect(ColorUtils.fromHex(ColorUtils.toHex(original)), equals(original));
      });
    });

    group('contrastColor', () {
      test('returns white (#FFFFFF) for pure black background', () {
        expect(
          ColorUtils.contrastColor(const Color(0xFF000000)),
          equals(const Color(0xFFFFFFFF)),
        );
      });

      test('returns black (#000000) for pure white background', () {
        expect(
          ColorUtils.contrastColor(const Color(0xFFFFFFFF)),
          equals(const Color(0xFF000000)),
        );
      });

      test('returns white for dark primary color', () {
        expect(
          ColorUtils.contrastColor(const Color(0xFF4F46E5)), // indigo — dark
          equals(const Color(0xFFFFFFFF)),
        );
      });

      test('returns black for light yellow', () {
        expect(
          ColorUtils.contrastColor(const Color(0xFFFEF9C3)), // light yellow
          equals(const Color(0xFF000000)),
        );
      });
    });
  });
}
