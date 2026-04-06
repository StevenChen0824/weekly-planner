import 'dart:math';

import 'package:flutter/material.dart';

abstract class ColorUtils {
  /// Parses a hex color string into a [Color].
  ///
  /// Accepts 6-digit (`FF0000`) or 8-digit (`80FF0000`) hex,
  /// with or without a leading `#`.
  /// Throws [ArgumentError] if the format is invalid.
  static Color fromHex(String hex) {
    final cleaned = hex.replaceFirst('#', '').toUpperCase();
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    } else if (cleaned.length == 8) {
      return Color(int.parse(cleaned, radix: 16));
    }
    throw ArgumentError('Invalid hex color: "$hex". Expected 6 or 8 hex digits.');
  }

  /// Converts a [Color] to a 6-digit uppercase hex string prefixed with `#`.
  /// Alpha channel is ignored.
  static String toHex(Color color) {
    final r = (color.r * 255.0).round().clamp(0, 255);
    final g = (color.g * 255.0).round().clamp(0, 255);
    final b = (color.b * 255.0).round().clamp(0, 255);
    return '#'
        '${r.toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${g.toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${b.toRadixString(16).padLeft(2, '0').toUpperCase()}';
  }

  /// Returns [Colors.black] or [Colors.white] depending on which provides
  /// better contrast against [background], using the WCAG relative luminance
  /// formula (threshold: 0.179).
  static Color contrastColor(Color background) {
    double toLinear(double c) {
      final normalized = c / 255;
      return normalized <= 0.03928
          ? normalized / 12.92
          : pow((normalized + 0.055) / 1.055, 2.4).toDouble();
    }

    final luminance = 0.2126 * toLinear((background.r * 255.0).round().clamp(0, 255).toDouble()) +
        0.7152 * toLinear((background.g * 255.0).round().clamp(0, 255).toDouble()) +
        0.0722 * toLinear((background.b * 255.0).round().clamp(0, 255).toDouble());

    return luminance > 0.179
        ? const Color(0xFF000000)
        : const Color(0xFFFFFFFF);
  }
}
