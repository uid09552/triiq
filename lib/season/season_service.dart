import 'package:flutter/foundation.dart';

import '../data/intervals_session.dart';
import '../data/models/local_activity.dart';
import '../data/models/local_event.dart';
import '../data/models/local_wellness.dart';
import '../data/planned_items.dart';
import '../data/repositories/activities_repository.dart';
import '../data/repositories/events_repository.dart';
import '../data/repositories/wellness_repository.dart';
import '../diagnostics/error_log.dart';
import '../evaluation/best_efforts.dart';
import '../evaluation/performance_curves.dart';
import '../evaluation/session_evaluator.dart' show sportFamily;
import '../plan/plan_models.dart';
import '../util/dates.dart';
import 'fitness_forecast.dart';
import 'illness_mode.dart';
import 'brick_analysis.dart';
import 'race_predictor.dart';
import 'run_estimator.dart';
import 'season_timeline.dart';
import '../util/clock.dart';

typedef _RunEvidenceData = ({
  List<RunEffort> races,
  List<RunEffort> efforts,
  double? criticalSpeed,
  double? dPrime,
  double? thresholdSpeed,
  double? weeklyKm,
  RunBacktest? backtest,
  DateTime today,
});

/// Everything the Season screen shows, computed from the local cache.
class SeasonSnapshot {
  const SeasonSnapshot({
    required this.today,
    required this.startCtl,
    required this.startAtl,
    required this.forecast,
    required this.races,
    required this.blocks,
    required this.conflicts,
    required this.health,
    required this.healthChanges,
    required this.horizon,
    this.assumedFrom,
  });

  final DateTime today;

  /// Fitness at the last day with data; null when nothing is synced.
  final double? startCtl;
  final double? startAtl;
  final List<ForecastDay> forecast;
  final List<SeasonRace> races;
  final List<SeasonBlock> blocks;
  final List<SeasonConflict> conflicts;
  final ({HealthIssue issue, HealthPhase phase})? health;
  final List<ReturnChange> healthChanges;
  final DateTime horizon;

  /// First day with no planned load: from here the forecast assumes the
  /// athlete keeps training at their current fitness level. Null when the
  /// plan covers the whole horizon.
  final DateTime? assumedFrom;

  bool get hasFitness => startCtl != null && startAtl != null;

  /// Projected form on the day of [race].
  ForecastDay? onRaceDay(SeasonRace race) => forecastOn(forecast, race.date);
}

typedef PlannedLoader = Future<List<LocalEvent>> Function(
  String oldest,
  String newest,
);

/// Reads the cache and runs the season / forecast / illness rules.
class SeasonService {
  SeasonService({
    PlannedLoader? planned,
    WellnessRepository? wellness,
    GoalStore? goals,
    DateTime Function()? clock,
  }) : _planned = planned ?? PlannedItemsRepository().getRange,
       _wellness = wellness ?? WellnessRepository(),
       _goals = goals ?? GoalStore(),
       _clock = clock ?? clockNow;

  final PlannedLoader _planned;
  final WellnessRepository _wellness;
  final GoalStore _goals;
  final DateTime Function() _clock;

  /// How far ahead the forecast and the timeline look by default.
  static const defaultHorizonDays = 240;

  Future<SeasonSnapshot> load({int horizonDays = defaultHorizonDays}) async {
    final today = dateOnly(_clock());
    final horizon = today.add(Duration(days: horizonDays));

    final wellness = await _wellness.getRange(
      isoDate(today.subtract(const Duration(days: 30))),
      isoDate(today),
    );
    LocalWellness? last;
    for (final w in wellness) {
      if (w.ctl != null &&
          w.atl != null &&
          (last == null || w.date.compareTo(last.date) > 0)) {
        last = w;
      }
    }

    final events = await _planned(
      isoDate(today.subtract(const Duration(days: 60))),
      isoDate(horizon),
    );

    final loadByDate = <String, double>{};
    DateTime? planEnd;
    final upcoming = <LocalEvent>[];
    for (final e in events) {
      final day = DateTime.tryParse(e.date);
      if (day == null) continue;
      if (e.isTraining && !dateOnly(day).isBefore(today)) {
        upcoming.add(e);
        // Races count at their planned load when they have one; a session
        // with a duration but no load counts as easy aerobic work.
        final secs = e.plannedTime ?? 0;
        final load =
            e.plannedLoad ??
            (secs > 0 ? (secs / 3600 * easyLoadPerHour).round() : null);
        if (load != null) {
          loadByDate.update(
            e.date,
            (v) => v + load,
            ifAbsent: () => load.toDouble(),
          );
          if (planEnd == null || day.isAfter(planEnd)) planEnd = dateOnly(day);
        }
      }
    }

    final races = <SeasonRace>[];
    for (final e in events) {
      final r = raceFromEvent(
        category: e.category,
        date: e.date,
        name: e.name,
        type: e.type,
      );
      if (r != null) races.add(r);
    }
    try {
      final goal = await _goals.load();
      final d = goal?.eventDate;
      if (d != null &&
          !dateOnly(d).isBefore(today) &&
          !races.any((r) => isoDate(r.date) == isoDate(d))) {
        races.add(
          SeasonRace(
            date: dateOnly(d),
            name: goal!.targetType,
            priority: 'A',
            sport: goal.sport,
          ),
        );
      }
    } catch (e) {
      debugPrint('SeasonService: no goal: $e');
    }
    races.sort((a, b) => a.date.compareTo(b.date));

    final health = currentHealthIssue(events, today);
    final windows = <({DateTime start, DateTime end})>[
      for (final e in events)
        if (e.category == 'SICK' || e.category == 'INJURED')
          if (DateTime.tryParse(e.date) case final s?)
            (
              start: dateOnly(s),
              end:
                  DateTime.tryParse(e.raw['end_date_local'] as String? ?? '') ??
                  today,
            ),
    ];

    // Beyond the last planned load, assume the athlete holds their current
    // fitness (daily load = CTL) rather than resting for months.
    final assumeFrom = planEnd == null
        ? today
        : planEnd.add(const Duration(days: 1));
    final forecast = last == null
        ? const <ForecastDay>[]
        : forecastFitness(
            startCtl: last.ctl!,
            startAtl: last.atl!,
            lastKnownDay: DateTime.parse(last.date),
            until: horizon,
            loadByDate: loadByDate,
            assumeFrom: assumeFrom,
            assumedLoad: last.ctl!,
          );

    return SeasonSnapshot(
      today: today,
      startCtl: last?.ctl,
      startAtl: last?.atl,
      forecast: forecast,
      races: races,
      blocks: buildSeason(races, today),
      conflicts: findConflicts([
        for (final r in races)
          if (!r.date.isBefore(today)) r,
      ], illness: windows),
      health: health,
      healthChanges: health == null
          ? const []
          : returnToTraining(
              issue: health.issue,
              planned: upcoming,
              today: today,
            ),
      horizon: horizon,
      assumedFrom: assumeFrom.isAfter(horizon) ? null : assumeFrom,
    );
  }
}

/// Builds [RaceInputs] from the cached curves and fitness for the Race
/// predictor screen.
class RaceInputsLoader {
  RaceInputsLoader({
    PerformanceCurvesRepository? curves,
    SeasonService? season,
    ActivitiesRepository? activities,
    EventsRepository? events,
    BestEffortsRepository? efforts,
    this.session,
  }) : _curves = curves ?? PerformanceCurvesRepository(),
       _season = season ?? SeasonService(),
       _activities = activities ?? ActivitiesRepository(),
       _events = events ?? EventsRepository(),
       _efforts = efforts ?? BestEffortsRepository();

  final PerformanceCurvesRepository _curves;
  final SeasonService _season;
  final ActivitiesRepository _activities;
  final EventsRepository _events;
  final BestEffortsRepository _efforts;

  /// Test seam for the threshold pace; the app's session when null.
  final IntervalsSession? session;

  Future<RaceInputs> load({DateTime? raceDay, bool hot = false}) async {
    Future<PerformanceCurves?> get(CurveSport s, CurveMetric m) async {
      try {
        return await _curves.load(s, m);
      } catch (e) {
        debugPrint('RaceInputsLoader: ${s.name}/${m.name}: $e');
        return _curves.cached(s, m);
      }
    }

    // Prefer the last 42 days (current form), then this season.
    CurvePeriod? best(PerformanceCurves? c) {
      if (c == null) return null;
      for (final id in const ['42d', 's0']) {
        final p = c.period(id);
        if (p != null && !p.isEmpty) return p;
      }
      return null;
    }

    List<({double metres, double seconds})> bests(PerformanceCurves? c) {
      final out = <({double metres, double seconds})>[];
      final seen = <double, double>{};
      for (final id in const ['s0', '42d']) {
        final p = c?.period(id);
        if (p == null) continue;
        for (final pt in p.points) {
          final cur = seen[pt.x];
          if (cur == null || pt.value < cur) seen[pt.x] = pt.value;
        }
      }
      seen.forEach((m, s) => out.add((metres: m, seconds: s)));
      return out;
    }

    final run = await get(CurveSport.run, CurveMetric.pace);
    final swim = await get(CurveSport.swim, CurveMetric.pace);
    final power = await get(CurveSport.ride, CurveMetric.power);
    final powerPeriod = best(power);
    final snapshot = await _season.load();
    double? form;
    if (raceDay != null && snapshot.forecast.isNotEmpty) {
      form = forecastOn(snapshot.forecast, raceDay)?.form;
    }
    final ftp = power?.period('s0')?.model?.ftp ?? powerPeriod?.model?.ftp;
    final evidence = await _runEvidence(run);
    return RaceInputs(
      runBests: bests(run),
      swimBests: bests(swim),
      powerCurve: [
        if (powerPeriod != null)
          for (final p in _merge(power)) (seconds: p.x, watts: p.value),
      ],
      ftp: ftp,
      ctl: snapshot.startCtl,
      raceDayForm: form,
      hot: hot,
      runRaces: evidence.races,
      runEfforts: evidence.efforts,
      runCriticalSpeed: evidence.criticalSpeed,
      runDPrime: evidence.dPrime,
      runThresholdSpeed: evidence.thresholdSpeed,
      weeklyRunKm: evidence.weeklyKm,
      runBacktest: evidence.backtest,
      today: evidence.today,
    );
  }

  /// What the 5 / 10 km estimate reads beyond the best curve points: races,
  /// dated training splits, the pace model, threshold and volume. Every read
  /// fails on its own, never the prediction.
  Future<_RunEvidenceData> _runEvidence(PerformanceCurves? curves) async {
    final today = dateOnly(clockNow());
    final yearAgo = isoDate(DateTime(today.year, today.month, today.day - 365));

    var runs = const <LocalActivity>[];
    // Run legs off the bike: efforts, but too slow to stand for a race.
    var offBike = const <String>{};
    try {
      final all = await _activities.getRange(yearAgo, isoDate(today));
      runs = [
        for (final a in all)
          if (sportFamily(a.type) == 'run') a,
      ];
      offBike = {
        for (final b in findBricks(all))
          if (b.kind == BrickKind.bikeRun) b.second.id,
      };
    } catch (e, st) {
      logCaught('race_inputs', e, st);
    }

    var raceDays = const <String>{};
    try {
      raceDays = {
        for (final e in await _events.getRange(yearAgo, isoDate(today)))
          if ((e.category ?? '').startsWith('RACE') &&
              (e.type == null || e.type == 'Run'))
            e.date,
      };
    } catch (e, st) {
      logCaught('race_inputs', e, st);
    }

    final races = <RunEffort>[];
    try {
      final longest = <String, LocalActivity>{};
      for (final a in runs) {
        final cur = longest[a.date];
        if (cur == null || (a.distance ?? 0) > (cur.distance ?? 0)) {
          longest[a.date] = a;
        }
      }
      for (final a in runs) {
        final flagged =
            a.raw['race'] == true ||
            a.raw['sub_type'] == 'RACE' ||
            (raceDays.contains(a.date) && identical(longest[a.date], a));
        if (!flagged || offBike.contains(a.id)) continue;
        final moving = a.movingTime;
        final elapsed = (a.raw['elapsed_time'] as num?)?.toInt();
        final distance = a.distance;
        if (moving == null || moving <= 0 || distance == null) continue;
        final seconds = elapsed != null && elapsed <= moving * 1.03
            ? elapsed
            : moving;
        races.add(
          RunEffort(
            metres: _snapDistance(distance),
            seconds: seconds.toDouble(),
            date: DateTime.tryParse(a.date),
            activityId: a.id,
            name: a.name,
            isRace: true,
          ),
        );
      }
    } catch (e, st) {
      logCaught('race_inputs', e, st);
    }
    final raceIds = {for (final r in races) r.activityId};

    final efforts = <RunEffort>[];
    final seen = <(double, double, String?)>{};
    void addEffort(
      double metres,
      double seconds,
      String? id,
      DateTime? date,
      String? name,
    ) {
      if (id != null && raceIds.contains(id)) return;
      if (!seen.add((metres, seconds, id))) return;
      efforts.add(
        RunEffort(
          metres: metres,
          seconds: seconds,
          date: date,
          activityId: id,
          name: name,
        ),
      );
    }

    CurveModel? model;
    try {
      var periods = [
        for (final id in const ['42d', 's0'])
          if (curves?.period(id) case final p? when !p.isEmpty) p,
      ];
      if (periods.isEmpty) {
        periods = [?curves?.period('s1')];
      }
      for (final period in periods) {
        for (final point in period.points) {
          final source = curves!.activities[point.activityId];
          addEffort(
            point.x,
            point.value,
            point.activityId,
            DateTime.tryParse(source?.date ?? ''),
            source?.name,
          );
        }
      }
      model = curves?.period('42d')?.model ?? curves?.period('s0')?.model;
    } catch (e, st) {
      logCaught('race_inputs', e, st);
    }

    try {
      for (final s in await _efforts.cachedAny(CurveSport.run)) {
        final date = DateTime.tryParse(s.date);
        for (var i = 0; i < effortDistances.length; i++) {
          final v = i < s.values.length ? s.values[i] : null;
          if (v != null) addEffort(effortDistances[i], v, s.id, date, null);
        }
      }
    } catch (e, st) {
      logCaught('race_inputs', e, st);
    }

    double? threshold;
    try {
      threshold = (session ?? IntervalsSession.instance)
          .settingsForSport('Run')
          ?.thresholdPace;
    } catch (e, st) {
      logCaught('race_inputs', e, st);
    }

    final since = isoDate(DateTime(today.year, today.month, today.day - 41));
    final weeklyKm = runs.isEmpty
        ? null
        : runs
                  .where((a) => a.date.compareTo(since) >= 0)
                  .fold(0.0, (s, a) => s + (a.distance ?? 0)) /
              6000;

    RunBacktest? backtest;
    try {
      backtest = backtestRuns(races: races, efforts: efforts);
    } catch (e, st) {
      logCaught('race_inputs', e, st);
    }

    return (
      races: races,
      efforts: efforts,
      criticalSpeed: model?.criticalSpeed,
      dPrime: model?.dPrime,
      thresholdSpeed: threshold,
      weeklyKm: weeklyKm,
      backtest: backtest,
      today: today,
    );
  }

  /// GPS drifts, so a race within 3 % of a standard distance counts as it.
  static double _snapDistance(double metres) {
    for (final d in const [
      3000.0,
      5000.0,
      10000.0,
      15000.0,
      16093.0,
      21097.5,
      42195.0,
    ]) {
      if ((metres - d).abs() <= d * 0.03) return d;
    }
    return metres;
  }

  /// The best watts per duration across this season and the last 42 days.
  Iterable<CurvePoint> _merge(PerformanceCurves? c) sync* {
    final best = <double, CurvePoint>{};
    for (final id in const ['s0', '42d']) {
      for (final p in c?.period(id)?.points ?? const <CurvePoint>[]) {
        final cur = best[p.x];
        if (cur == null || p.value > cur.value) best[p.x] = p;
      }
    }
    yield* best.values;
  }
}
