import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/plan/brick_plan.dart';
import 'package:triiq/plan/knowledge.dart';
import 'package:triiq/plan/plan_engine.dart';
import 'package:triiq/plan/plan_models.dart';
import 'package:triiq/plan/race_plan.dart';
import 'package:triiq/season/season_timeline.dart';

void main() {
  final engine = PlanEngine(
    TrainingKnowledge.parse(File('docs/okf.md').readAsStringSync()),
  );
  final monday = DateTime(2026, 8, 31);

  const goal = Goal(
    targetType: 'long_distance',
    weekdays: {1, 2, 3, 4, 5, 6, 7},
    weeklyHours: 12,
    sport: Goal.triathlon,
    baselineWeeklyLoad: 400,
    weeks: 4,
    holdEvery4th: false,
  );

  TrainingPlan plan(Goal g, {List<SeasonRace> races = const []}) {
    final result = engine.generate(
      goal: g,
      startDate: monday,
      recentWeeklyLoads: null,
      currentCtl: 50,
      today: DateTime(2026, 8, 26),
      races: races,
    );
    expect(result.failure?.message, isNull);
    return result.plan!;
  }

  // Sunday of week 2.
  final race = SeasonRace(
    date: DateTime(2026, 9, 13),
    name: 'River | Sprint',
    priority: 'B',
  );

  group('races', () {
    test('nothing on the day, openers before, easy days after', () {
      final base = plan(goal);
      final eased = plan(goal, races: [race]);

      Iterable<PlanSession> on(TrainingPlan p, DateTime d) =>
          p.sessions.where((s) => s.date == d);
      expect(on(eased, race.date), isEmpty);
      for (final s in on(eased, DateTime(2026, 9, 12))) {
        expect(s.templateId, openersTemplateId);
      }
      for (var d = 14; d <= 18; d++) {
        for (final s in on(eased, DateTime(2026, 9, d))) {
          expect(s.slot, SessionSlot.z2);
          expect(s.isStrength, isFalse);
        }
      }
      expect(eased.weeks[1].plannedLoad, lessThan(base.weeks[1].plannedLoad));
      // Days before the 7-day taper are untouched.
      List<int> earlier(TrainingPlan p) => [
        for (final s in p.sessions)
          if (s.date.isBefore(DateTime(2026, 9, 6))) s.load,
      ];
      expect(earlier(eased), earlier(base));
      expect(
        eased.weeks[3].projectedCtlEnd,
        lessThan(base.weeks[3].projectedCtlEnd!),
      );

      final note = eased.weeks[1].notes.map(parseRaceNote).nonNulls.single;
      expect(note.name, 'River | Sprint');
      expect(note.loadBefore, base.weeks[1].plannedLoad);
    });

    test('no taper keeps the days before as they were', () {
      final g = goal.copyWith(raceTaper: {'2026-09-13': 0});
      final base = plan(goal);
      final eased = plan(g, races: [race]);
      List<int> loads(TrainingPlan p) => [
        for (final s in p.weeks[1].sessions)
          if (s.date.isBefore(race.date)) s.load,
      ];
      expect(loads(eased), loads(base));
      expect(eased.sessions.where((s) => s.date == race.date), isEmpty);
    });

    test('the target event is left to the taper of the plan itself', () {
      final g = goal.copyWith(eventDate: race.date, clearWeeks: true);
      expect(secondaryRaces(g, [race]), isEmpty);
    });
  });

  group('bricks', () {
    test('off by default', () {
      expect(plan(goal).sessions.where(isBrickRun), isEmpty);
    });

    test('a run follows the long ride without growing the week much', () {
      final base = plan(goal);
      final p = plan(goal.copyWith(brickEvery: 1));
      for (final week in p.weeks) {
        final brick = week.sessions.singleWhere(isBrickRun);
        final ride = week.sessions.singleWhere(
          (s) => s.sport == 'Ride' && s.slot == SessionSlot.long,
        );
        expect(brick.date, ride.date);
        expect(brick.minutes, brickRunMinutes);
        expect(
          week.sessions.where((s) => s.date == ride.date && !s.isStrength),
          hasLength(2),
        );
        expect(
          (week.plannedLoad - base.weeks[week.index].plannedLoad).abs(),
          lessThanOrEqualTo(brick.load),
        );
      }
    });

    test('every second week', () {
      final p = plan(goal.copyWith(brickEvery: 2));
      expect(
        [for (final w in p.weeks) w.sessions.any(isBrickRun)],
        [true, false, true, false],
      );
    });

    test('one session a day leaves no room, and says so', () {
      final p = plan(goal.copyWith(brickEvery: 1, maxSessionsPerDay: 1));
      expect(p.sessions.where(isBrickRun), isEmpty);
      expect(p.weeks.first.notes, contains(noteBrick));
    });

    test('only for triathlon', () {
      final p = plan(goal.copyWith(brickEvery: 1, sport: 'Run'));
      expect(p.sessions.where(isBrickRun), isEmpty);
    });
  });

  test('the new choices survive saving the goal', () {
    final g = goal.copyWith(brickEvery: 2, raceTaper: {'2026-09-13': 3});
    final back = Goal.fromJson(g.toJson());
    expect(back.brickEvery, 2);
    expect(back.raceTaper, {'2026-09-13': 3});
  });
}
