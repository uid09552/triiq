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

  group('brick doses by race distance', () {
    PlanSession? brickOf(PlanWeek w) =>
        w.sessions.where(isBrickRun).firstOrNull;

    const dosed = Goal(
      targetType: 'long_distance',
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      weeklyHours: 14,
      sport: Goal.triathlon,
      baselineWeeklyLoad: 500,
      weeks: 8,
      brickEvery: 1,
      raceDistance: 'half70',
    );

    test('a goal without a distance keeps dates, minutes and loads', () {
      final p = plan(goal.copyWith(brickEvery: 2));
      for (final s in p.sessions.where(isBrickRun)) {
        expect(s.templateId, brickRunTemplateId);
        expect(s.minutes, brickRunMinutes);
        expect(s.load, 22);
        expect(s.description, '- 10m 70% Pace\n- 10m 85% Pace');
      }
      expect(
        [for (final w in p.weeks) w.sessions.any(isBrickRun)],
        [true, false, true, false],
      );
    });

    for (final weeks in [8, 12]) {
      test('stages over $weeks weeks ending at the event', () {
        final g = dosed.copyWith(
          weeks: weeks,
          eventDate: monday.add(Duration(days: weeks * 7 - 1)),
          brickEvery: 2,
        );
        final p = plan(g);
        final eligible = [
          for (final w in p.weeks)
            if (const {'build', 'build_plus', 'peak'}.contains(w.phase)) w,
        ];
        expect(brickOf(eligible.last), isNotNull);
        final stages = [
          for (final w in eligible)
            if (brickOf(w) != null) brickStageOf(brickOf(w)!.templateId)!,
        ];
        expect(stages.first, BrickStage.first);
        expect(stages.last, BrickStage.specific);
        // Never back to an earlier stage.
        for (var i = 1; i < stages.length; i++) {
          expect(stages[i].index, greaterThanOrEqualTo(stages[i - 1].index));
        }
        for (final w in p.weeks) {
          if (!eligible.contains(w)) expect(brickOf(w), isNull);
        }
      });
    }

    test('minutes follow the distance, capped by the easy run', () {
      expect(
        [for (final s in BrickStage.values) brickMinutes('sprint', s)],
        [15, 20, 20],
      );
      expect(
        [for (final s in BrickStage.values) brickMinutes('full140', s)],
        [20, 30, 45],
      );
      for (final distance in Goal.raceDistances) {
        final base = plan(dosed.copyWith(brickEvery: 0));
        final p = plan(dosed.copyWith(raceDistance: distance));
        for (final w in p.weeks) {
          final brick = brickOf(w);
          if (brick == null) continue;
          final stage = brickStageOf(brick.templateId)!;
          expect(
            brick.minutes,
            lessThanOrEqualTo(brickMinutes(distance, stage)),
          );
          expect(brick.minutes, greaterThanOrEqualTo(15));
          int run(PlanWeek week) => week.sessions
              .where((s) => s.sport == 'Run')
              .fold(0, (a, s) => a + s.minutes);
          expect(run(w) - run(base.weeks[w.index]), lessThanOrEqualTo(15));
          for (final line in brick.description.split('\n')) {
            expect(line, contains('% Pace'));
          }
        }
      }
    });
  });

  test('openers and recovery sessions name pace for runs and swims', () {
    final eased = plan(goal, races: [race]);
    final touched = eased.sessions.where(
      (s) =>
          s.templateId == openersTemplateId ||
          s.templateId == recoveryTemplateId,
    );
    expect(touched, isNotEmpty);
    for (final s in touched) {
      for (final line in s.description.split('\n')) {
        if (!line.contains('%')) continue;
        expect(line.contains(' Pace'), s.sport != 'Ride', reason: s.sport);
      }
    }
  });

  test('a long-day note names the sport', () {
    final p = plan(
      goal.copyWith(longDays: {'Ride': 6, 'Run': 7}, weekdays: {6, 7, 2, 4}),
      races: const [],
    );
    for (final w in p.weeks) {
      for (final n in w.notes) {
        expect(n, isNot(contains('PlanEngine')));
      }
    }
  });

  test('the race distance survives saving the goal, and is optional', () {
    final g = goal.copyWith(raceDistance: 'olympic');
    expect(Goal.fromJson(g.toJson()).raceDistance, 'olympic');
    final old = goal.toJson()
      ..remove('raceDistance')
      ..remove('brickEvery');
    expect(Goal.fromJson(old).raceDistance, isNull);
    expect(Goal.fromJson(old).brickEvery, 0);
  });

  test('the new choices survive saving the goal', () {
    final g = goal.copyWith(brickEvery: 2, raceTaper: {'2026-09-13': 3});
    final back = Goal.fromJson(g.toJson());
    expect(back.brickEvery, 2);
    expect(back.raceTaper, {'2026-09-13': 3});
  });
}
