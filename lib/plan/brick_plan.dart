import 'dart:math' as math;

import 'knowledge.dart';
import 'load_curve.dart';
import 'plan_models.dart';

/// Template id of the run that makes a brick: the run straight off the long
/// ride. Stored with the session, so a saved plan still knows its bricks.
const brickRunTemplateId = 'brick_run';

/// [PlanWeek.notes] code: a brick was due but the long-ride day was full.
const noteBrick = 'brick';

/// Length of the run off the bike for a goal without a race distance.
const brickRunMinutes = 20;

/// Load of that run: half easy, half at race effort.
const _brickTssPerHour = 66;

const _brickPhases = {buildPhase, 'build_plus', 'peak'};

/// Where in the build a brick sits.
enum BrickStage { first, build, specific }

/// Minutes and, for [BrickStage.build] / [BrickStage.specific], the main
/// set's % of threshold pace per race distance. Judgement calls: bricks
/// practise the first minutes off the bike, so they stay short.
const _brickDoses =
    <
      String,
      ({int first, int build, int specific, int buildPct, int specificPct})
    >{
      'sprint': (
        first: 15,
        build: 20,
        specific: 20,
        buildPct: 88,
        specificPct: 96,
      ),
      'olympic': (
        first: 15,
        build: 20,
        specific: 30,
        buildPct: 88,
        specificPct: 93,
      ),
      'half70': (
        first: 20,
        build: 30,
        specific: 40,
        buildPct: 84,
        specificPct: 88,
      ),
      'full140': (
        first: 20,
        build: 30,
        specific: 45,
        buildPct: 82,
        specificPct: 82,
      ),
    };

/// The brick length for [distance] at [stage]; [brickRunMinutes] for a
/// distance without a dose.
int brickMinutes(String distance, BrickStage stage) {
  final d = _brickDoses[distance];
  if (d == null) return brickRunMinutes;
  return switch (stage) {
    BrickStage.first => d.first,
    BrickStage.build => d.build,
    BrickStage.specific => d.specific,
  };
}

bool isBrickRun(PlanSession s) =>
    s.templateId == brickRunTemplateId ||
    s.templateId.startsWith('$brickRunTemplateId.');

/// The stage of a brick's template id; null for one without a distance.
BrickStage? brickStageOf(String templateId) {
  for (final stage in BrickStage.values) {
    if (templateId == '$brickRunTemplateId.${stage.name}') return stage;
  }
  return null;
}

/// Adds a short run after the long ride in the build weeks of a triathlon
/// plan, every [Goal.brickEvery] weeks. The run's minutes come out of an
/// easy run of the same week, so the week doesn't grow much.
///
/// With a [Goal.raceDistance] the weeks are counted back from the last build
/// week, so that one has a brick, and the dose follows the stage; without,
/// every brick is [brickRunMinutes], counted from the first build week.
List<PlanWeek> addBricks(Goal goal, List<PlanWeek> weeks) {
  if (!goal.isTriathlon || goal.brickEvery <= 0) return weeks;
  final eligible = [
    for (final w in weeks)
      if (_brickPhases.contains(w.phase)) w.index,
  ];
  final distance = goal.raceDistance;
  final tapers = weeks.any((w) => isTaperPhase(w.phase));
  final window = tapers ? 3 : (eligible.length / 3).ceil();
  var placed = 0;
  return [
    for (final week in weeks)
      () {
        final i = eligible.indexOf(week.index);
        if (i < 0) return week;
        final due = distance == null
            ? i % goal.brickEvery == 0
            : (eligible.length - 1 - i) % goal.brickEvery == 0;
        if (!due) return week;
        final stage = distance == null
            ? null
            : i >= eligible.length - window
            ? (placed == 0 ? BrickStage.build : BrickStage.specific)
            : placed == 0
            ? BrickStage.first
            : BrickStage.build;
        final result = _withBrick(goal, week, stage);
        if (result.sessions.any(isBrickRun)) placed++;
        return result;
      }(),
  ];
}

/// The brick run itself: the legacy 20 minutes without a [stage], else the
/// stage's dose, never longer than the easy run it replaces allows.
({String id, String name, int minutes, int load, double low, String steps})
_brickContent(Goal goal, BrickStage? stage, PlanSession? donor) {
  if (stage == null) {
    return (
      id: brickRunTemplateId,
      name: 'Brick run',
      minutes: brickRunMinutes,
      load: (brickRunMinutes / 60 * _brickTssPerHour).round(),
      low: brickRunMinutes / 2,
      steps: '- 10m 70% Pace\n- 10m 85% Pace',
    );
  }
  final distance = goal.raceDistance!;
  final dose = brickMinutes(distance, stage);
  final minutes = math.min(
    dose,
    donor == null ? 20 : math.max(15, donor.minutes),
  );
  final spec = _brickDoses[distance] ?? _brickDoses['olympic']!;
  final main = stage == BrickStage.specific ? spec.specificPct : spec.buildPct;
  final parts = stage == BrickStage.first
      ? [(minutes, 76, 'easy, short quick steps')]
      : [
          (5, 78, 'find your rhythm, quick steps'),
          (
            minutes - 10,
            main,
            stage == BrickStage.specific ? 'race effort' : 'steady',
          ),
          (5, 75, 'ease down'),
        ];
  var load = 0.0;
  var low = 0;
  for (final (m, pct, _) in parts) {
    load += m / 60 * (pct / 100) * (pct / 100) * 100;
    if (pct <= 84) low += m;
  }
  return (
    id: '$brickRunTemplateId.${stage.name}',
    name: switch (stage) {
      BrickStage.first => 'Brick run: first steps',
      BrickStage.build => 'Brick run',
      BrickStage.specific => 'Brick run: race effort',
    },
    minutes: minutes,
    load: load.round(),
    low: low.toDouble(),
    steps: [for (final (m, pct, cue) in parts) '- ${m}m $pct% Pace $cue']
        .join('\n'),
  );
}

PlanWeek _withBrick(Goal goal, PlanWeek week, BrickStage? stage) {
  final ride = week.sessions
      .where((s) => s.sport == 'Ride' && s.slot == SessionSlot.long)
      .firstOrNull;
  if (ride == null) return week;
  final sameDay = week.sessions
      .where((s) => s.date == ride.date && !identical(s, ride) && !s.isStrength)
      .toList();
  // An easy run already on the ride day becomes the brick run.
  final easyRuns = week.sessions.where(
    (s) => s.sport == 'Run' && s.slot == SessionSlot.z2,
  );
  final donor =
      sameDay
          .where((s) => s.sport == 'Run' && s.slot == SessionSlot.z2)
          .firstOrNull ??
      easyRuns.firstOrNull;
  // The brick is two sessions; anything else that day moves to a day with
  // room for it.
  final moved = <PlanSession, DateTime>{};
  final counts = <DateTime, int>{};
  for (final s in week.sessions.where((s) => !s.isStrength)) {
    counts[s.date] = (counts[s.date] ?? 0) + 1;
  }
  var fits = goal.effectiveMaxPerDay >= 2;
  for (final other in sameDay.where((s) => !identical(s, donor))) {
    final free =
        [
          for (final d in goal.weekdays.toList()..sort())
            DateTime(
              week.startDate.year,
              week.startDate.month,
              week.startDate.day + d - 1,
            ),
        ].where(
          (d) => d != ride.date && (counts[d] ?? 0) < goal.effectiveMaxPerDay,
        );
    if (free.isEmpty) {
      fits = false;
      break;
    }
    // The emptiest day, so sessions don't pile up.
    final to = free.reduce(
      (a, b) => (counts[b] ?? 0) < (counts[a] ?? 0) ? b : a,
    );
    moved[other] = to;
    counts[to] = (counts[to] ?? 0) + 1;
  }
  if (!fits) {
    return week.withSessions(week.sessions, notes: [...week.notes, noteBrick]);
  }

  final content = _brickContent(goal, stage, donor);
  final brick = PlanSession(
    weekIndex: week.index,
    date: ride.date,
    slot: SessionSlot.z2,
    templateId: content.id,
    name: content.name,
    sport: 'Run',
    minutes: content.minutes,
    load: content.load,
    lowMinutes: content.low,
    description: content.steps,
  );

  final sessions = <PlanSession>[];
  for (final s in week.sessions) {
    if (!identical(s, donor)) {
      sessions.add(moved.containsKey(s) ? s.copyWith(date: moved[s]) : s);
      continue;
    }
    // What's left of the easy run, if it is still worth going out for.
    final left = s.minutes - content.minutes;
    if (s.date != ride.date && left >= 20) {
      sessions.add(scaleSession(s, left / s.minutes));
    }
  }
  sessions.insert(sessions.indexOf(ride) + 1, brick);
  sessions.sort((a, b) => a.date.compareTo(b.date));
  return week.withSessions(sessions);
}

/// [s] with its duration, load and step minutes scaled by [factor].
PlanSession scaleSession(PlanSession s, double factor) {
  int scale(int minutes) => math.max(1, (minutes * factor).round());
  return PlanSession(
    weekIndex: s.weekIndex,
    date: s.date,
    slot: s.slot,
    templateId: s.templateId,
    name: s.name,
    sport: s.sport,
    minutes: scale(s.minutes),
    load: scale(s.load),
    lowMinutes: s.lowMinutes * factor,
    // A set written in distances is shortened by its repeats.
    description: s.description.contains('mtr')
        ? s.description.replaceAllMapped(
            RegExp(r'^(\d+)x$', multiLine: true),
            (m) => '${scale(int.parse(m[1]!))}x',
          )
        : s.description.replaceAllMapped(
            RegExp(r'(\d+)m (\d+%)'),
            (m) => '${scale(int.parse(m[1]!))}m ${m[2]}',
          ),
    techniqueFocus: s.techniqueFocus,
  );
}
