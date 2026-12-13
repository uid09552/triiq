import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/screens/activities/planned_session_insights.dart';
import 'package:triiq/screens/calendar/calendar_day_marker.dart';
import 'package:triiq/theme/app_theme.dart';

/// Pixel snapshots of the recent visual work in light and dark mode
/// (CLAUDE.md "Design": check both). Fonts are the test font, so the
/// pictures only show shapes and colours, which is what they guard.
///
/// Refresh after an intended change:
/// `flutter test --update-goldens test/goldens`
void main() {
  Widget host(Brightness b, Widget child) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(b),
    home: Scaffold(
      body: RepaintBoundary(
        key: const ValueKey('shot'),
        child: Builder(
          builder: (context) => ColoredBox(
            color: Theme.of(context).colorScheme.surface,
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    ),
  );

  for (final b in Brightness.values) {
    testWidgets('done / planned / plan-session markers (${b.name})', (t) async {
      await t.binding.setSurfaceSize(const Size(360, 96));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        host(
          b,
          Builder(
            builder: (context) {
              final s = Theme.of(context).colorScheme;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  CalendarDayMarker(type: 'Run', color: s.primary, size: 32),
                  CalendarDayMarker(
                    type: 'Ride',
                    color: s.tertiary,
                    size: 32,
                    kind: MarkerKind.planned,
                  ),
                  CalendarDayMarker(
                    type: 'Swim',
                    color: s.secondary,
                    size: 32,
                    kind: MarkerKind.triiqPlan,
                  ),
                ],
              );
            },
          ),
        ),
      );
      await expectLater(
        find.byKey(const ValueKey('shot')),
        matchesGoldenFile('markers_${b.name}.png'),
      );
    });

    testWidgets('intensity profile (${b.name})', (t) async {
      await t.binding.setSurfaceSize(const Size(360, 170));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(
        host(
          b,
          const IntensityProfile(
            sport: 'cycle',
            ftp: 250,
            segments: [
              IntensitySegment(600, 55, '55%'),
              IntensitySegment(300, 95, '95%'),
              IntensitySegment(120, 50, '50%'),
              IntensitySegment(300, 95, '95%'),
              IntensitySegment(120, 50, '50%'),
              IntensitySegment(300, 110, '110%'),
              IntensitySegment(480, 55, '55%'),
            ],
          ),
        ),
      );
      await expectLater(
        find.byKey(const ValueKey('shot')),
        matchesGoldenFile('intensity_${b.name}.png'),
      );
    });
  }
}
