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
}
