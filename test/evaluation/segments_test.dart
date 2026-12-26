import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/evaluation/activity_route.dart';
import 'package:triiq/evaluation/segments.dart';

import '../support/segment_tracks.dart';

/// A run east along y = 0 from [from] to [to], reached from its own approach.
SegmentTrack _run(
  String id, {
  double speed = 3,
  double from = 0,
  double to = 800,
  (double, double) side = (0, 500),
  double y = 0,
  SegmentSport sport = SegmentSport.run,
  double step = 10,
  double noise = 5,
}) => track(
  id,
  route(
    [
      (from + side.$1, y + side.$2),
      (from, y),
      (to, y),
      (to - side.$1, y - side.$2),
    ],
    speed: speed,
    noise: noise,
    seed: id.hashCode,
    step: step,
  ),
  sport: sport,
);

void main() {
  test('three runs over the same stretch make one segment', () {
    final segments = detectSegments([
      _run('a', side: (0, 300)),
      _run('b', side: (0, -300)),
      _run('c', side: (-300, 0)),
    ]);
    expect(segments, hasLength(1));
    expect(segments.single.efforts, hasLength(3));
    expect(segments.single.length, lessThanOrEqualTo(1000));
    expect(segments.single.length, greaterThanOrEqualTo(600));
  });

  test('a long shared road never exceeds the maximum length', () {
    for (final (sport, max, length) in [
      (SegmentSport.run, 1000.0, 3000.0),
      (SegmentSport.ride, 5000.0, 12000.0),
    ]) {
      final segments = detectSegments([
        _run('a', to: length, sport: sport),
        _run('b', to: length, sport: sport),
      ]);
      expect(segments, isNotEmpty);
      for (final s in segments) {
        expect(s.length, lessThanOrEqualTo(max));
      }
    }
  });

  test('no activity is in more than two segments', () {
    // Six separate shared stretches in the same two activities.
    final way = <(double, double)>[
      for (var i = 0; i < 6; i++) ...[(0, i * 500.0), (700, i * 500.0)],
    ];
    final segments = detectSegments([
      track('a', route(way)),
      track('b', route(way, speed: 4)),
      track('c', route(way, speed: 5)),
    ]);
    expect(segments, isNotEmpty);
    for (final id in ['a', 'b', 'c']) {
      expect(
        segments.where((s) => s.effortOf(id) != null).length,
        lessThanOrEqualTo(maxSegmentsPerActivity),
      );
    }
  });

  test('the opposite direction and a parallel road do not match', () {
    final there = route([(0, 0), (900, 0)]);
    final back = route([(900, 0), (0, 0)]);
    expect(detectSegments([track('a', there), track('b', back)]), isEmpty);
    expect(
      detectSegments([_run('a'), _run('b', y: 150, side: (-200, 0))]),
      isEmpty,
    );
  });

  test('runs and rides on one road are not mixed', () {
    expect(
      detectSegments([
        _run('a'),
        _run('b', sport: SegmentSport.ride, to: 1500),
      ]),
      isEmpty,
    );
  });

  test('laps count once with the fastest lap, and need another activity', () {
    const lap = <(double, double)>[
      (0, 0),
      (800, 0),
      (800, 200),
      (0, 200),
      (0, 0),
    ];
    final slow = route(lap);
    final fast = route(lap, speed: 5);
    final gap = slow.times.last + 1;
    final three = track(
      'laps',
      ActivityRoute(
        [...slow.points, ...fast.points, ...slow.points],
        times: [
          ...slow.times,
          for (final t in fast.times) gap + t,
          for (final t in slow.times) gap * 2 + fast.times.last + t,
        ],
      ),
    );
    expect(detectSegments([three]), isEmpty);
    final segments = detectSegments([three, track('b', route(lap, speed: 4))]);
    expect(segments, isNotEmpty);
    for (final s in segments) {
      expect(s.efforts, hasLength(2));
      expect(
        s.effortOf('laps')!.seconds,
        closeTo(s.length / 5, s.length / 5 * 0.05),
      );
    }
  });

  test('times follow the speed, fastest first', () {
    final segment = detectSegments([
      _run('slow', speed: 2.5, side: (0, 300), noise: 1),
      _run('fast', speed: 4, side: (0, -300), noise: 1),
      _run('mid', speed: 3, side: (-300, 0), noise: 1),
    ]).single;
    expect(
      [for (final e in segment.efforts) e.activityId],
      ['fast', 'mid', 'slow'],
    );
    for (final (e, speed) in [
      for (var i = 0; i < 3; i++) (segment.efforts[i], [4.0, 3.0, 2.5][i]),
    ]) {
      expect(
        e.seconds,
        closeTo(segment.length / speed, segment.length / speed * .03),
      );
    }
  });

  test('sparse ride points on a winding road still match', () {
    const way = <(double, double)>[
      (0, 0),
      (600, 80),
      (1200, -60),
      (1800, 100),
      (2400, 0),
      (3000, 90),
    ];
    final segments = detectSegments([
      track('a', route(way, step: 120, speed: 8), sport: SegmentSport.ride),
      track(
        'b',
        route(way, step: 113, speed: 9, noise: 5),
        sport: SegmentSport.ride,
      ),
    ]);
    expect(segments, isNotEmpty);
  });

  test('deterministic, safe on bad input, and survives JSON', () {
    final tracks = [
      _run('a', to: 2000),
      _run('b', to: 2000),
      track('empty', route([(0, 0), (1, 1)])),
      track('short', route([(0, 0), (100, 0)])),
    ];
    final first = detectSegments(tracks);
    final json = [for (final s in first) s.toJson()];
    expect([for (final s in detectSegments(tracks)) s.toJson()], json);
    expect([for (final j in json) FrequentSegment.fromJson(j).toJson()], json);
    expect(detectSegments(const []), isEmpty);
  });
}
