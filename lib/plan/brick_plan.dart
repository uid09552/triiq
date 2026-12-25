import 'dart:math' as math;

import 'knowledge.dart';
import 'load_curve.dart';
import 'plan_models.dart';

/// Template id of the run that makes a brick: the run straight off the long
/// ride. Stored with the session, so a saved plan still knows its bricks.
const brickRunTemplateId = 'brick_run';

/// [PlanWeek.notes] code: a brick was due but the long-ride day was full.
const noteBrick = 'brick';

/// Length of the run off the bike.
const brickRunMinutes = 20;

/// Load of that run: half easy, half at race effort.
const _brickTssPerHour = 66;

const _brickPhases = {buildPhase, 'build_plus', 'peak'};

bool isBrickRun(PlanSession s) => s.templateId == brickRunTemplateId;

/// Adds a short run after the long ride in the build weeks of a triathlon
/// plan, every [Goal.brickEvery] weeks. The run's minutes come out of an
/// easy run of the same week, so the week doesn't grow much.
List<PlanWeek> addBricks(Goal goal, List<PlanWeek> weeks) {
  if (!goal.isTriathlon || goal.brickEvery <= 0) return weeks;
  var due = 0;
  return [
    for (final week in weeks)
      if (!_brickPhases.contains(week.phase))
        week
      else if (due++ % goal.brickEvery != 0)
        week
      else
        _withBrick(goal, week),
  ];
}

PlanWeek _withBrick(Goal goal, PlanWeek week) {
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

  final brick = PlanSession(
    weekIndex: week.index,
    date: ride.date,
    slot: SessionSlot.z2,
    templateId: brickRunTemplateId,
    name: 'Brick run',
    sport: 'Run',
    minutes: brickRunMinutes,
    load: (brickRunMinutes / 60 * _brickTssPerHour).round(),
    lowMinutes: brickRunMinutes / 2,
    description: '- 10m 70%\n- 10m 85%',
  );

  final sessions = <PlanSession>[];
  for (final s in week.sessions) {
    if (!identical(s, donor)) {
      sessions.add(moved.containsKey(s) ? s.copyWith(date: moved[s]) : s);
      continue;
    }
    // What's left of the easy run, if it is still worth going out for.
    final left = s.minutes - brickRunMinutes;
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
    description: s.description.replaceAllMapped(
      RegExp(r'(\d+)m (\d+%)'),
      (m) => '${scale(int.parse(m[1]!))}m ${m[2]}',
    ),
    techniqueFocus: s.techniqueFocus,
  );
}
