import 'dart:math' as math;
import 'dart:typed_data';

import 'package:triiq/evaluation/activity_route.dart';
import 'package:triiq/evaluation/segments.dart';

const _lat0 = 48.0, _lng0 = 11.0;
const _mPerDeg = 111195.0;

RoutePoint pointAt(double x, double y) => RoutePoint(
  _lat0 + y / _mPerDeg,
  _lng0 + x / (_mPerDeg * math.cos(_lat0 * math.pi / 180)),
);

/// Waypoints in metres (x east, y north), driven at [speed] m/s with a fix
/// every [step] metres and ±[noise] metres of GPS noise.
ActivityRoute route(
  List<(double, double)> waypoints, {
  double speed = 3,
  double step = 10,
  double noise = 0,
  int seed = 1,
}) {
  final random = math.Random(seed);
  double jitter() => noise * (random.nextDouble() * 2 - 1);
  final points = <RoutePoint>[];
  final times = <double>[];
  var travelled = 0.0;
  var next = 0.0;
  for (var i = 1; i < waypoints.length; i++) {
    final (ax, ay) = waypoints[i - 1];
    final (bx, by) = waypoints[i];
    final length = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
    while (length > 0 && next <= travelled + length) {
      final f = (next - travelled) / length;
      points.add(
        pointAt(ax + (bx - ax) * f + jitter(), ay + (by - ay) * f + jitter()),
      );
      times.add(next / speed);
      next += step;
    }
    travelled += length;
  }
  return ActivityRoute(points, times: times);
}

SegmentTrack track(
  String id,
  ActivityRoute r, {
  SegmentSport sport = SegmentSport.run,
}) => SegmentTrack(
  id: id,
  sport: sport,
  lat: Float64List.fromList([for (final p in r.points) p.lat]),
  lng: Float64List.fromList([for (final p in r.points) p.lng]),
  time: Float64List.fromList(r.times),
);
