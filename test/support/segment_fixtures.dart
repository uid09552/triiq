import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/evaluation/activity_route.dart';

import 'segment_tracks.dart';

LocalActivity activity(
  String id, {
  String type = 'Run',
  int day = 1,
  Map<String, dynamic> raw = const {},
}) => LocalActivity(
  id: id,
  date:
      '2026-${(1 + day ~/ 28).toString().padLeft(2, '0')}-'
      '${(1 + day % 28).toString().padLeft(2, '0')}',
  type: type,
  name: 'Activity $id',
  movingTime: 1800,
  distance: 5000,
  trainingLoad: 30,
  raw: raw,
  syncedAt: DateTime(2026, 11, 1),
);

/// The same 800 m road at [speed] m/s.
ActivityRoute road({double speed = 3}) =>
    route([(0, 0), (800, 0)], speed: speed);
