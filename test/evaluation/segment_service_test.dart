import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:triiq/data/db/app_database.dart';
import 'package:triiq/data/repositories/activities_repository.dart';
import 'package:triiq/evaluation/activity_route.dart';
import 'package:triiq/evaluation/segment_service.dart';
import 'package:triiq/evaluation/segments.dart';

import '../support/segment_fixtures.dart';

void main() {
  late Directory dir;
  late AppDatabase database;
  late ActivitiesRepository activities;
  var fetches = 0;
  var detections = 0;
  var offline = false;

  setUp(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    dir = await Directory.systemTemp.createTemp('triiq_segments');
    database = AppDatabase.atPath(p.join(dir.path, 'triiq.db'));
    activities = ActivitiesRepository(database: database);
    fetches = 0;
    detections = 0;
    offline = false;
  });

  tearDown(() async {
    await database.close();
    await dir.delete(recursive: true);
  });

  SegmentService service({bool isolate = false}) => SegmentService(
    database: database,
    routes: ActivityRouteRepository(
      database: database,
      fetch: (id) async {
        fetches++;
        if (offline) throw StateError('offline');
        return road(speed: 2.5 + id.length % 3);
      },
    ),
    run: isolate
        ? null
        : (tracks) async {
            detections++;
            return detectSegments(tracks);
          },
  );

  test('compares the latest 50 outdoor runs and rides only', () async {
    await activities.upsertAll([
      for (var i = 0; i < 60; i++) activity('r$i', day: 100 + i),
      activity('swim', type: 'Swim', day: 200),
      activity('turbo', type: 'Ride', day: 201, raw: {'trainer': true}),
      activity('virtual', type: 'VirtualRide', day: 202),
    ]);
    final result = await service().load();
    expect(result.candidates, segmentPoolSize);
    expect(result.activities.keys, isNot(contains('swim')));
    expect(result.activities.keys, isNot(contains('turbo')));
    expect(result.activities.keys, isNot(contains('virtual')));
    expect(result.activities.keys, contains('r59'));
    expect(result.activities.keys, isNot(contains('r9')));
    expect(fetches, segmentPoolSize);
    expect(result.of(SegmentSport.run), hasLength(1));
    expect(result.missing, 0);
  });

  test('cached until the activities change', () async {
    await activities.upsertAll([activity('a'), activity('bb', day: 2)]);
    final first = await service().load();
    expect(first.segments, hasLength(1));
    expect(first.forActivity('a'), hasLength(1));
    expect(first.numberOf(first.segments.single), 1);
    await service().load();
    expect((fetches, detections), (2, 1));
    expect(await service().cached(), hasLength(1));

    await activities.upsertAll([activity('ccc', day: 3)]);
    final next = await service().load();
    expect((fetches, detections), (3, 2));
    expect(next.segments.single.efforts, hasLength(3));
  });

  test('never fetches when told not to', () async {
    await activities.upsertAll([activity('a'), activity('bb', day: 2)]);
    final result = await service().load(fetchMissing: false);
    expect(fetches, 0);
    expect(result.segments, isEmpty);
    expect(result.missing, 2);
    expect(detections, 0);
  });

  test('offline stops after one chunk and reports what is missing', () async {
    offline = true;
    await activities.upsertAll([
      for (var i = 0; i < 12; i++) activity('r$i', day: i),
    ]);
    final result = await service().load();
    expect(fetches, 4);
    expect(result.missing, 12);
    expect(result.segments, isEmpty);
  });

  test('an unreadable stored result is recomputed', () async {
    await activities.upsertAll([activity('a'), activity('bb', day: 2)]);
    await service().load();
    final db = await database.database;
    await db.update(
      'activity_streams',
      {'data': 'nonsense'},
      where: 'activity_id = ?',
      whereArgs: ['segments:v1'],
    );
    expect(await service().cached(), isNull);
    expect((await service().load()).segments, hasLength(1));
    expect(detections, 2);
  });

  test('detects in a real isolate', () async {
    await activities.upsertAll([activity('a'), activity('bb', day: 2)]);
    expect((await service(isolate: true).load()).segments, hasLength(1));
  });
}
