import '../season/season_timeline.dart';
import '../util/dates.dart';
import 'brick_plan.dart';
import 'load_curve.dart';
import 'knowledge.dart';
import 'plan_models.dart';

/// Eases a plan around the races that are not its target: a short taper
/// before, nothing but the race on the day, easy days after. Pure, and run
/// after the sessions are placed, so the rest of the plan is unchanged.

const openersTemplateId = 'race_openers';
const recoveryTemplateId = 'race_recovery';

const _taperScale = 0.7;
const _recoveryScale = 0.6;

/// The taper lengths the athlete can pick for a race of [priority]; a C
/// race only ever gets openers the day before.
List<int> taperChoices(String priority) => switch (priority) {
  'A' => const [0, 7, 14],
  'B' => const [0, 3, 7],
  _ => const [],
};

/// Days of taper for [race]: the athlete's choice, else its priority's.
int taperDaysFor(Goal goal, SeasonRace race) =>
    goal.raceTaper[isoDate(race.date)] ?? race.taperDays;

/// The races a plan for [goal] eases around: all but the target itself.
List<SeasonRace> secondaryRaces(Goal goal, List<SeasonRace> races) => [
  for (final r in races)
    if (goal.eventDate == null || isoDate(r.date) != isoDate(goal.eventDate!))
      r,
];

/// [PlanWeek.notes] code for a race in or around a week.
String raceNote(SeasonRace race, int loadBefore) =>
    'race|${isoDate(race.date)}|${race.priority}|$loadBefore|${race.name}';

({DateTime date, String priority, int loadBefore, String name})? parseRaceNote(
  String note,
) {
  final parts = note.split('|');
  if (parts.length < 5 || parts.first != 'race') return null;
  final date = DateTime.tryParse(parts[1]);
  final load = int.tryParse(parts[3]);
  if (date == null || load == null) return null;
  return (
    date: date,
    priority: parts[2],
    loadBefore: load,
    name: parts.sublist(4).join('|'),
  );
}

int _daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// [weeks] eased around [races]. [currentCtl] restarts the fitness
/// projection, which changes with the load.
List<PlanWeek> applyRaces(
  Goal goal,
  List<PlanWeek> weeks,
  List<SeasonRace> races, {
  double? currentCtl,
}) {
  final others = secondaryRaces(goal, races);
  if (others.isEmpty) return weeks;

  var ctl = currentCtl;
  return [
    for (final week in weeks)
      () {
        final touched = <SeasonRace>{};
        final sessions = <PlanSession>[];
        final openersDays = <DateTime>{};
        for (final s in week.sessions) {
          final (result, race) = _ease(goal, s, others, openersDays);
          if (race != null) touched.add(race);
          if (result != null) sessions.add(result);
        }
        // A race in this week is named even when no session had to move.
        for (final r in others) {
          final day = _daysBetween(week.startDate, r.date);
          if (day >= 0 && day < 7) touched.add(r);
        }
        var eased = week.withSessions(sessions);
        if (touched.isNotEmpty) {
          final before = week.plannedLoad;
          eased = eased.withRaces(
            targetLoad: before == 0
                ? week.targetLoad
                : week.targetLoad * eased.plannedLoad / before,
            notes: [
              ...week.notes,
              for (final r
                  in touched.toList()..sort((a, b) => a.date.compareTo(b.date)))
                raceNote(r, before),
            ],
          );
        }
        if (ctl != null) {
          ctl = CurveLimits.nextCtl(ctl!, eased.plannedLoad.toDouble());
          eased = eased.withRaces(projectedCtlEnd: ctl);
        }
        return eased;
      }(),
  ];
}

/// What happens to [s]: removed, turned into openers or recovery, shortened,
/// or left alone — and the race responsible.
(PlanSession?, SeasonRace?) _ease(
  Goal goal,
  PlanSession s,
  List<SeasonRace> races,
  Set<DateTime> openersDays,
) {
  // The strictest rule wins: race day, day before, recovery, then taper.
  for (final r in races) {
    if (_daysBetween(s.date, r.date) == 0) return (null, r);
  }
  for (final r in races) {
    if (_daysBetween(s.date, r.date) == 1 && taperDaysFor(goal, r) > 0) {
      if (s.isStrength || !openersDays.add(s.date)) return (null, r);
      return (_openers(s), r);
    }
  }
  for (final r in races) {
    final since = _daysBetween(r.date, s.date);
    if (since > 0 && since <= r.recoveryDays) {
      return (s.isStrength ? null : _recovery(s), r);
    }
  }
  for (final r in races) {
    final until = _daysBetween(s.date, r.date);
    if (until > 1 && until <= taperDaysFor(goal, r)) {
      if (s.isStrength) return (null, r);
      return (scaleSession(s, _taperScale), r);
    }
  }
  return (s, null);
}

PlanSession _openers(PlanSession s) => PlanSession(
  weekIndex: s.weekIndex,
  date: s.date,
  slot: SessionSlot.intervals,
  templateId: openersTemplateId,
  name: 'Race openers',
  sport: s.sport,
  minutes: 25,
  load: 22,
  lowMinutes: 22,
  description: _openersSteps(s.sport),
);

/// Run and swim percentages are of threshold pace, so they say so; a bare
/// percentage would be read as % of FTP.
String _paceSuffix(String sport) =>
    sport == 'Run' || sport == 'Swim' ? ' Pace' : '';

String _openersSteps(String sport) {
  final p = _paceSuffix(sport);
  final hard = sport == 'Swim' ? 100 : 105;
  return '- 10m 65%$p\n3x\n  - 1m $hard%$p\n  - 2m 60%$p\n- 6m 60%$p';
}

PlanSession _recovery(PlanSession s) {
  final easy = s.slot == SessionSlot.z2;
  final scaled = scaleSession(s, _recoveryScale);
  if (easy) return scaled;
  final minutes = scaled.minutes;
  return PlanSession(
    weekIndex: s.weekIndex,
    date: s.date,
    slot: SessionSlot.z2,
    templateId: recoveryTemplateId,
    name: 'Recovery',
    sport: s.sport,
    minutes: minutes,
    load: (minutes / 60 * 45).round(),
    lowMinutes: minutes.toDouble(),
    description: '- ${minutes}m 62%${_paceSuffix(s.sport)}',
  );
}
