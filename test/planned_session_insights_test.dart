import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/screens/activities/planned_session_insights.dart';
import 'package:triiq/widgets/workout_steps.dart';

void main() {
  test('stepSeconds reads times, skips distances', () {
    expect(stepSeconds('8m'), 480);
    expect(stepSeconds('1h30m'), 5400);
    expect(stepSeconds('30s'), 30);
    expect(stepSeconds('300mtr'), isNull);
  });

  test('repeat blocks are unrolled with their targets', () {
    final segs = intensitySegments(
      parseWorkoutText(
        'Warmup\n- 10m 60%\n3x\n  - 5m 105%\n  - 2m 50%\n- 5m Z1\n',
      ),
    );
    expect(segs.length, 8);
    expect(
      segs.fold<double>(0, (a, s) => a + s.seconds),
      10 * 60 + 3 * 420 + 300,
    );
    expect(segs[1].percent, 105);
    expect(segs.last.percent, 50);
  });

  test('swim distance steps get a duration from threshold speed', () {
    expect(stepMeters('300mtr'), 300);
    expect(stepMeters('1.5km'), 1500);
    expect(stepMeters('8m'), isNull);
    final segs = intensitySegments(
      parseWorkoutText('- 400mtr 100%\n- 200mtr Z1\n'),
      sport: 'swim',
      thresholdSpeed: 1.0,
    );
    expect(segs.length, 2);
    expect(segs[0].seconds, closeTo(400, 0.1));
    expect(segs[1].seconds, closeTo(200 / 0.5, 0.1));
  });

  test('absolute targets: watts, run and swim pace', () {
    const seg = IntensitySegment(60, 90, '90%');
    expect(absoluteTarget(seg, sport: 'cycle', ftp: 250), '225 W');
    expect(absoluteTarget(seg, sport: 'run', thresholdSpeed: 4.0), '4:38 /km');
    expect(
      absoluteTarget(seg, sport: 'swim', thresholdSpeed: 1.0),
      '1:51 /100 m',
    );
    expect(absoluteTarget(seg, sport: 'cycle'), isNull);
  });

  testWidgets('tapping a bar shows its duration, target and watts', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IntensityProfile(
            segments: const [
              IntensitySegment(300, 60, '60%'),
              IntensitySegment(600, 100, '100%'),
            ],
            sport: 'cycle',
            ftp: 200,
          ),
        ),
      ),
    );
    expect(find.text('100% = 200 W'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('intensity-bar-1')));
    await t.pump();
    expect(find.text('10 min · 100% · 200 W'), findsOneWidget);
  });
}
