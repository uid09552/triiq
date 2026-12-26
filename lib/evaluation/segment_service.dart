import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show compute;
import 'package:sqflite/sqflite.dart';

import '../data/db/app_database.dart';
import '../data/models/local_activity.dart';
import '../data/repositories/activities_repository.dart';
import '../diagnostics/error_log.dart';
import '../util/clock.dart';
import 'activity_route.dart';
import 'segments.dart';
import 'session_evaluator.dart' show sportFamily;

typedef SegmentRunner = Future<List<FrequentSegment>> Function(
  List<SegmentTrack> tracks,
);

/// The frequent segments of the latest activities.
class SegmentsResult {
  const SegmentsResult({
    this.segments = const [],
    this.activities = const {},
    this.candidates = 0,
    this.missing = 0,
  });

  final List<FrequentSegment> segments;

  /// The activities compared, by id, for names and dates.
  final Map<String, LocalActivity> activities;

  /// Activities compared, and how many of their tracks couldn't be loaded.
  final int candidates, missing;

  List<FrequentSegment> of(SegmentSport sport) => [
    for (final s in segments)
      if (s.sport == sport) s,
  ];

  /// 1-based rank within its sport.
  int numberOf(FrequentSegment segment) =>
      of(segment.sport).indexOf(segment) + 1;

  List<FrequentSegment> forActivity(String id) => [
    for (final s in segments)
      if (s.effortOf(id) != null) s,
  ];
}

/// Finds frequent segments in the latest [segmentPoolSize] outdoor runs and
/// rides, entirely on this device: only missing GPS tracks of the athlete's
/// own activities are fetched. The result is kept in SQLite beside the other
/// cached streams and recomputed when the set of tracks changes.
class SegmentService {
  SegmentService({
    ActivitiesRepository? activities,
    ActivityRouteRepository? routes,
    AppDatabase? database,
    SegmentRunner? run,
  }) : _activities = activities ?? ActivitiesRepository(database: database),
       _routes = routes ?? ActivityRouteRepository(database: database),
       _database = database ?? AppDatabase.instance,
       _run = run ?? _inIsolate;

  final ActivitiesRepository _activities;
  final ActivityRouteRepository _routes;
  final AppDatabase _database;
  final SegmentRunner _run;

  static const _key = 'segments:v1';
  static const _chunk = 4;

  static Future<List<FrequentSegment>> _inIsolate(List<SegmentTrack> tracks) =>
      compute(detectSegments, tracks);

  Future<SegmentsResult> load({
    bool fetchMissing = true,
    bool force = false,
    void Function(int done, int total)? onProgress,
    bool Function()? cancelled,
  }) async {
    final pool = await _pool();
    final activities = {for (final a in pool) a.id: a};
    final ids = activities.keys.toList();
    var stamps = await _routes.cachedStamps(ids);

    if (fetchMissing) {
      final todo = [
        for (final id in ids)
          if (!stamps.containsKey(id)) id,
      ];
      var done = ids.length - todo.length;
      if (todo.isNotEmpty) onProgress?.call(done, ids.length);
      for (var i = 0; i < todo.length; i += _chunk) {
        if (cancelled?.call() ?? false) return const SegmentsResult();
        final chunk = todo.skip(i).take(_chunk).toList();
        final ok = await Future.wait(chunk.map(_fetch));
        done += chunk.length;
        onProgress?.call(done, ids.length);
        // Nothing gets through: offline or not connected.
        if (!ok.contains(true)) break;
      }
      stamps = await _routes.cachedStamps(ids);
    }

    SegmentsResult result(List<FrequentSegment> segments) => SegmentsResult(
      segments: segments,
      activities: activities,
      candidates: ids.length,
      missing: ids.length - stamps.length,
    );

    final fingerprint = [
      'v1|',
      for (final id in ids)
        if (stamps[id] != null)
          '${sportFamily(activities[id]!.type) == 'run' ? 'r' : 'b'}'
              '$id:${stamps[id]},',
    ].join();
    final stored = await _stored();
    if (!force && stored != null && stored.$1 == fingerprint) {
      return result(stored.$2);
    }
    if (cancelled?.call() ?? false) return const SegmentsResult();

    final tracks = <SegmentTrack>[];
    for (final id in ids) {
      if (!stamps.containsKey(id)) continue;
      final ActivityRoute? route;
      try {
        route = await _routes.cached(id);
      } catch (error, stack) {
        logCaught('segments', error, stack);
        continue;
      }
      if (route == null || route.isEmpty || !route.hasTimes) continue;
      tracks.add(
        SegmentTrack(
          id: id,
          sport: sportFamily(activities[id]!.type) == 'run'
              ? SegmentSport.run
              : SegmentSport.ride,
          lat: Float64List.fromList([for (final p in route.points) p.lat]),
          lng: Float64List.fromList([for (final p in route.points) p.lng]),
          time: Float64List.fromList(route.times),
        ),
      );
    }
    final comparable = SegmentSport.values.any(
      (s) => tracks.where((t) => t.sport == s).length >= minEfforts,
    );
    final segments = comparable ? await _run(tracks) : <FrequentSegment>[];

    final db = await _database.database;
    await db.insert('activity_streams', {
      'activity_id': _key,
      'data': jsonEncode({
        'fingerprint': fingerprint,
        'segments': [for (final s in segments) s.toJson()],
      }),
      'fetched_at': clockNow().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return result(segments);
  }

  /// The stored result as it is, without looking for changes.
  Future<List<FrequentSegment>?> cached() async => (await _stored())?.$2;

  Future<(String, List<FrequentSegment>)?> _stored() async {
    final db = await _database.database;
    final rows = await db.query(
      'activity_streams',
      where: 'activity_id = ?',
      whereArgs: [_key],
    );
    if (rows.isEmpty) return null;
    try {
      final j =
          jsonDecode(rows.first['data'] as String) as Map<String, dynamic>;
      return (
        j['fingerprint'] as String,
        [
          for (final s in j['segments'] as List)
            FrequentSegment.fromJson(s as Map<String, dynamic>),
        ],
      );
    } catch (error, stack) {
      logCaught('segments', error, stack);
      return null;
    }
  }

  /// The latest outdoor runs and rides, newest first. Paged, so the whole
  /// history is never decoded.
  Future<List<LocalActivity>> _pool() async {
    const page = segmentPoolSize;
    final out = <LocalActivity>[];
    for (var offset = 0; out.length < segmentPoolSize; offset += page) {
      final rows = await _activities.getPage(limit: page, offset: offset);
      out.addAll(rows.where(hasRouteMap));
      if (rows.length < page) break;
    }
    return out.take(segmentPoolSize).toList();
  }

  Future<bool> _fetch(String id) async {
    try {
      await _routes.load(id);
      return true;
    } catch (error, stack) {
      logCaught('segments', error, stack);
      return false;
    }
  }
}
