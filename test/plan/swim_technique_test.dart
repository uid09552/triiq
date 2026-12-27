import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/intervals_steps.dart';
import 'package:triiq/plan/brick_plan.dart';
import 'package:triiq/plan/knowledge.dart';
import 'package:triiq/plan/plan_engine.dart';
import 'package:triiq/plan/plan_models.dart';
import 'package:triiq/plan/swim_technique.dart';
import 'package:triiq/season/season_timeline.dart';
import 'package:triiq/widgets/workout_steps.dart';

void main() {
  final knowledge = TrainingKnowledge.parse(
    File('docs/okf.md').readAsStringSync(),
  );
  final engine = PlanEngine(knowledge);
  final monday = DateTime(2026, 8, 31);

  group('rendered sets', () {
    for (final set in knowledge.swimSets) {
      for (final minutes in const [30, 45, 60, 75]) {
        test('${set.id} at $minutes min', () {
          final r = renderSwimSet(set, knowledge.drills, minutes);
          expect(r.minutes, minutes);
          expect(r.seconds, closeTo(minutes * 60, minutes * 6));
          expect(r.metres % 25, 0);
          expect(r.metres, inInclusiveRange(1000, 5500));
          expect(r.hardShare, lessThanOrEqualTo(0.25));
          expect(RegExp(r'\d+m\b').hasMatch(r.description), isFalse);
          for (final line in r.description.split('\n')) {
            final words = line
                .replaceFirst(RegExp(r'^\s*- \d+mtr \d+% Pace '), '')
                .replaceFirst(RegExp(r'^\s*- \d+s rest$'), '')
                .replaceFirst(RegExp(r'^\d+x$'), '');
            expect(RegExp(r'\d').hasMatch(words), isFalse, reason: line);
          }
          final lines = parseWorkoutText(r.description);
          expect(unparsedStepLines(lines), 0);
          expect(lines.whereType<WorkoutRepeat>(), isNotEmpty);
          expect(
            fixSwimDistanceUnits(r.description, durationMinutes: minutes),
            r.description,
          );

          // Shoulder limits.
          final metresOf = <String, int>{};
          var repeat = 1;
          for (final line in r.description.split('\n')) {
            final header = RegExp(r'^(\d+)x$').firstMatch(line);
            if (header != null) {
              repeat = int.parse(header[1]!);
              continue;
            }
            if (!line.startsWith('  ')) repeat = 1;
            final step = RegExp(r'- (\d+)mtr \d+% Pace (.*)').firstMatch(line);
            if (step == null) continue;
            for (final what in const ['Paddles', 'scull', 'band']) {
              if (step[2]!.contains(what)) {
                metresOf[what] =
                    (metresOf[what] ?? 0) + repeat * int.parse(step[1]!);
              }
            }
          }
          expect(metresOf['Paddles'] ?? 0, lessThanOrEqualTo(300));
          expect(metresOf['scull'] ?? 0, lessThanOrEqualTo(200));
          expect(metresOf['band'] ?? 0, lessThanOrEqualTo(300));
          expect(
            metresOf.containsKey('Paddles') && metresOf.containsKey('band'),
            isFalse,
          );
        });
      }
    }

    test('no two high-load sets follow each other in a rotation', () {
      for (final level in [SwimLevel.advanced, SwimLevel.specialist]) {
        final sets = swimSetsFor(knowledge.swimSets, level);
        expect(sets, hasLength(5));
        for (var i = 0; i < sets.length; i++) {
          final next = sets[(i + 1) % sets.length];
          expect(
            sets[i].load == 'high' && next.load == 'high',
            isFalse,
            reason: '${sets[i].id} then ${next.id}',
          );
        }
      }
    });
  });

  group('in a plan', () {
    const goal = Goal(
      targetType: 'long_distance',
      sport: Goal.triathlon,
      weekdays: {1, 2, 3, 4, 5, 6, 7},
      weeklyHours: 14,
      baselineWeeklyLoad: 500,
      weeks: 8,
      holdEvery4th: false,
      sportMix: {'Swim': 30, 'Ride': 40, 'Run': 30},
    );

    TrainingPlan plan(Goal g, {List<SeasonRace> races = const []}) => engine
        .generate(
          goal: g,
          startDate: monday,
          recentWeeklyLoads: null,
          today: DateTime(2026, 8, 26),
          races: races,
        )
        .plan!;

    Iterable<PlanSession> sets(TrainingPlan p) =>
        p.sessions.where((s) => swimSetIdOf(s.templateId) != null);

    test('standard keeps the old sessions', () {
      final p = plan(goal);
      expect(sets(p), isEmpty);
      expect(
        p.sessions.where((s) => s.techniqueFocus).map((s) => s.weekIndex),
        [0, 2, 4, 6],
      );
    });

    test('advanced every second week, specialist every build week', () {
      final base = plan(goal);
      final advanced = plan(goal.copyWith(swimLevel: 'advanced'));
      final specialist = plan(goal.copyWith(swimLevel: 'specialist'));
      expect([for (final s in sets(advanced)) s.weekIndex], [0, 2, 4, 6]);
      expect(
        [for (final s in sets(specialist)) s.weekIndex],
        [0, 1, 2, 3, 4, 5, 6, 7],
      );
      expect(
        [for (final s in sets(advanced)) swimSetIdOf(s.templateId)],
        ['adv_catch', 'adv_rotation', 'adv_timing', 'adv_line'],
      );
      for (var i = 0; i < 8; i++) {
        expect(
          advanced.weeks[i].plannedLoad,
          base.weeks[i].plannedLoad,
          reason: 'week $i',
        );
      }
    });

    test('none in a recovery or taper week', () {
      final p = plan(
        goal.copyWith(
          swimLevel: 'specialist',
          holdEvery4th: true,
          eventDate: monday.add(const Duration(days: 55)),
        ),
      );
      for (final s in sets(p)) {
        expect(const [
          'build',
          'build_plus',
          'peak',
        ], contains(p.weeks[s.weekIndex].phase));
      }
    });

    test('a race taper shortens the repeats of a set', () {
      final s = sets(plan(goal.copyWith(swimLevel: 'advanced'))).first;
      final shorter = scaleSession(s, 0.5);
      int repeats(PlanSession x) => [
        for (final m in RegExp(
          r'^(\d+)x$',
          multiLine: true,
        ).allMatches(x.description))
          int.parse(m[1]!),
      ].fold(0, (a, b) => a + b);
      expect(repeats(shorter), lessThan(repeats(s)));
      expect(shorter.description, contains('mtr'));
    });

    test('the level survives saving the goal', () {
      final g = goal.copyWith(swimLevel: 'specialist');
      expect(Goal.fromJson(g.toJson()).swimLevel, 'specialist');
      expect(
        Goal.fromJson(goal.toJson()..remove('swimLevel')).swimLevel,
        isNull,
      );
    });
  });
}
