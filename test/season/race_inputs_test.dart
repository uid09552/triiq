import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/data/models/local_event.dart';
import 'package:triiq/data/repositories/activities_repository.dart';
import 'package:triiq/data/repositories/events_repository.dart';
import 'package:triiq/evaluation/performance_curves.dart';
import 'package:triiq/season/season_service.dart';
import 'package:triiq/util/clock.dart';

class _NoCurves implements PerformanceCurvesRepository {
  @override
  Future<PerformanceCurves> load(
    CurveSport sport,
    CurveMetric metric, {
    bool force = false,
  }) async => throw StateError('offline');

  @override
  Future<PerformanceCurves?> cached(
    CurveSport sport,
    CurveMetric metric,
  ) async => null;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Activities implements ActivitiesRepository {
  _Activities(this.list);

  final List<LocalActivity> list;

  @override
  Future<List<LocalActivity>> getRange(String oldest, String newest) async =>
      list;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Events implements EventsRepository {
  _Events(this.list);

  final List<LocalEvent> list;

  @override
  Future<List<LocalEvent>> getRange(String oldest, String newest) async => list;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _BrokenActivities implements ActivitiesRepository {
  @override
  Future<List<LocalActivity>> getRange(String oldest, String newest) async =>
      throw StateError('broken');

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

LocalActivity run(
  String id,
  String date,
  double distance,
  int moving, {
  Map<String, dynamic> raw = const {},
}) => LocalActivity(
  id: id,
  date: date,
  type: 'Run',
  name: id,
  movingTime: moving,
  distance: distance,
  trainingLoad: null,
  raw: raw,
  syncedAt: DateTime(2026),
);

void main() {
  setUp(() => debugSetClock(() => DateTime(2026, 6, 1, 9)));
  tearDown(() => debugSetClock(null));

  test(
    'races come from the flag or a race event, snapped to distance',
    () async {
      final inputs = await RaceInputsLoader(
        curves: _NoCurves(),
        activities: _Activities([
          run('flag', '2026-05-01', 5080, 1200, raw: {'race': true}),
          run('event', '2026-05-10', 9850, 2500, raw: {'elapsed_time': 2510}),
          run('warmup', '2026-05-10', 2000, 700),
          run('easy', '2026-05-12', 8000, 3000),
        ]),
        events: _Events([
          LocalEvent(
            id: 'e',
            date: '2026-05-10',
            category: 'RACE_B',
            type: 'Run',
            name: 'City 10k',
            description: null,
            plannedLoad: null,
            plannedTime: null,
            plannedDistance: null,
            indoor: false,
            raw: const {},
            syncedAt: DateTime(2026),
          ),
        ]),
      ).load();
      expect(
        [for (final r in inputs.runRaces) (r.activityId, r.metres, r.seconds)],
        [('flag', 5000.0, 1200.0), ('event', 10000.0, 2510.0)],
      );
      expect(
        inputs.weeklyRunKm,
        closeTo((5080 + 9850 + 2000 + 8000) / 6000, 0.01),
      );
    },
  );

  test('a run off the bike is an effort, not a race', () async {
    LocalActivity at(
      String id,
      String type,
      String start, {
      bool race = false,
    }) {
      final a = run(
        id,
        start.substring(0, 10),
        type == 'Run' ? 10000 : 40000,
        type == 'Run' ? 2900 : 3600,
        raw: {'start_date_local': start, if (race) 'race': true},
      );
      return LocalActivity(
        id: a.id,
        date: a.date,
        type: type,
        name: a.name,
        movingTime: a.movingTime,
        distance: a.distance,
        trainingLoad: null,
        raw: a.raw,
        syncedAt: a.syncedAt,
      );
    }

    final inputs = await RaceInputsLoader(
      curves: _NoCurves(),
      activities: _Activities([
        at('ride', 'Ride', '2026-05-03T08:00:00'),
        at('offBike', 'Run', '2026-05-03T09:05:00', race: true),
        at('ride2', 'Ride', '2026-05-17T08:00:00'),
        at('triRun', 'Run', '2026-05-17T09:05:00'),
        at('solo', 'Run', '2026-05-24T09:00:00', race: true),
      ]),
      events: _Events([
        LocalEvent(
          id: 'tri',
          date: '2026-05-17',
          category: 'RACE_A',
          type: null,
          name: 'Triathlon',
          description: null,
          plannedLoad: null,
          plannedTime: null,
          plannedDistance: null,
          indoor: false,
          raw: const {},
          syncedAt: DateTime(2026),
        ),
      ]),
    ).load();

    expect([for (final r in inputs.runRaces) r.activityId], ['solo']);
  });

  test('a failing repository still returns inputs', () async {
    final inputs = await RaceInputsLoader(
      curves: _NoCurves(),
      activities: _BrokenActivities(),
      events: _Events(const []),
    ).load();
    expect(inputs.runRaces, isEmpty);
    expect(inputs.weeklyRunKm, isNull);
  });
}
