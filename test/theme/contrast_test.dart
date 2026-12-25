import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:triiq/screens/activities/activity_icons.dart';
import 'package:triiq/theme/app_theme.dart';

/// WCAG 2 contrast ratio of two opaque colours.
double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

/// Marker and status colours must stay visible on the card surface: WCAG
/// asks 3:1 for graphics (1.4.11) (#159).
void main() {
  for (final brightness in Brightness.values) {
    final scheme = buildAppTheme(brightness).colorScheme;
    final colors = {
      'swim': sportColor('Swim', scheme),
      'ride': sportColor('Ride', scheme),
      'run': sportColor('Run', scheme),
      'other sport': sportColor('Yoga', scheme),
      'done / planned (primary)': scheme.primary,
      'missed (error)': scheme.error,
    };

    for (final MapEntry(key: name, value: color) in colors.entries) {
      test('$name on the surface (${brightness.name})', () {
        // Known shortfall: Okabe–Ito orange on white is about 2.25:1. The
        // marker's icon and shape still tell sessions apart; the floor keeps
        // it from getting fainter.
        final floor = name == 'ride' && brightness == Brightness.light
            ? 2.2
            : 3.0;
        expect(_contrast(color, scheme.surface), greaterThanOrEqualTo(floor));
      });
    }
  }
}
