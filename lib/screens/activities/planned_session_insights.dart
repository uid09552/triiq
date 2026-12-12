import 'package:flutter/material.dart';

import '../../data/models/local_event.dart';
import '../../data/repositories/activities_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../util/dates.dart';
import '../../widgets/section_card.dart';
import '../../widgets/workout_steps.dart';
import '../settings/weekly_targets_settings.dart';
import '../settings/year_goals_progress.dart';
import '../settings/year_goals_settings.dart';
import '../today/weekly_targets_row.dart';
import 'activity_icons.dart';

/// One bar of the intensity profile: how long, how hard (percent of
/// threshold; null when the target is not a percentage).
class IntensitySegment {
  const IntensitySegment(this.seconds, this.percent, this.target);
  final double seconds;
  final double? percent;
  final String? target;
}

final _timeToken = RegExp(r'(\d+(?:\.\d+)?)\s*(h|min|m|s)(?![a-z])');

/// Seconds in a step amount such as `8m`, `30s`, `1h30m`; null for a
/// distance (`300mtr`) or anything unreadable.
double? stepSeconds(String amount) {
  var total = 0.0;
  var any = false;
  for (final m in _timeToken.allMatches(amount)) {
    final v = double.parse(m.group(1)!);
    total += switch (m.group(2)) {
      'h' => v * 3600,
      's' => v,
      _ => v * 60,
    };
    any = true;
  }
  return any ? total : null;
}

/// Intensity of a step as % of threshold, also for `Z1`..`Z7` targets.
double? stepPercent(WorkoutStep s) {
  final p = s.percent;
  if (p != null) return p;
  final z = RegExp(r'^Z(\d)', caseSensitive: false).firstMatch(s.target ?? '');
  if (z == null) return null;
  const byZone = [50.0, 65.0, 83.0, 98.0, 113.0, 130.0, 150.0];
  final i = int.parse(z.group(1)!) - 1;
  return byZone[i.clamp(0, byZone.length - 1)];
}

/// The timed steps of [lines] in order, repeat blocks unrolled.
List<IntensitySegment> intensitySegments(List<WorkoutLine> lines) {
  List<IntensitySegment> block(int from, int level, int to) {
    final out = <IntensitySegment>[];
    var i = from;
    while (i < to) {
      final l = lines[i];
      if (l is WorkoutRepeat) {
        var end = i + 1;
        while (end < to && lines[end].level > l.level) {
          end++;
        }
        final inner = block(i + 1, l.level + 1, end);
        for (var n = 0; n < l.count; n++) {
          out.addAll(inner);
        }
        i = end;
        continue;
      }
      if (l is WorkoutStep) {
        final s = stepSeconds(l.amount);
        if (s != null && s > 0) {
          out.add(IntensitySegment(s, stepPercent(l), l.target));
        }
      }
      i++;
    }
    return out;
  }

  return block(0, 0, lines.length);
}

/// The planned session's intensity over time: one bar per step, as wide as
/// it lasts and as tall as it is hard, coloured by zone, with the targets
/// written under the distinct levels.
class IntensityProfile extends StatelessWidget {
  const IntensityProfile({super.key, required this.segments});

  final List<IntensitySegment> segments;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final total = segments.fold<double>(0, (a, s) => a + s.seconds);
    final targets = <String>[];
    for (final s in segments) {
      final t = s.target;
      if (t != null && !targets.contains(t)) targets.add(t);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: targets.join(', '),
          child: SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final s in segments)
                  Expanded(
                    flex: (s.seconds / total * 1000).round().clamp(1, 1000),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 0.5),
                      child: FractionallySizedBox(
                        heightFactor: ((s.percent ?? 70) / 130).clamp(0.12, 1),
                        alignment: Alignment.bottomCenter,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: intensityColor(s.percent, scheme),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (targets.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final t in targets)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: intensityColor(
                          segments.firstWhere((s) => s.target == t).percent,
                          scheme,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(t, style: theme.textTheme.labelSmall),
                  ],
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The intensity profile card for [event], or nothing when its description
/// holds no timed steps.
Widget? plannedIntensityCard(AppLocalizations l10n, LocalEvent event) {
  final text = event.description;
  if (text == null || text.trim().isEmpty) return null;
  final segments = intensitySegments(parseWorkoutText(text));
  if (segments.isEmpty) return null;
  return SectionCard(
    key: const ValueKey('planned-intensity'),
    icon: Icons.show_chart,
    title: l10n.plannedIntensityTitle,
    child: IntensityProfile(segments: segments),
  );
}

/// What this session adds to the week's hours target and the year's
/// distance goal of its sport: done so far, this session on top, the goal.
class PlannedGoalContribution extends StatefulWidget {
  PlannedGoalContribution({
    super.key,
    required this.event,
    ActivitiesRepository? activities,
    WeeklyTargetsSettings? targets,
    YearGoalsSettings? yearGoals,
  }) : activities = activities ?? ActivitiesRepository(),
       targets = targets ?? WeeklyTargetsSettings.instance,
       yearGoals = yearGoals ?? YearGoalsSettings.instance;

  final LocalEvent event;
  final ActivitiesRepository activities;
  final WeeklyTargetsSettings targets;
  final YearGoalsSettings yearGoals;

  @override
  State<PlannedGoalContribution> createState() =>
      _PlannedGoalContributionState();
}

class _PlannedGoalContributionState extends State<PlannedGoalContribution> {
  double _weekHours = 0;
  double _yearKm = 0;

  String? get _sport => canonicalSport(widget.event.type);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sport = _sport;
    if (sport == null) return;
    try {
      final day = DateTime.parse(widget.event.date);
      final monday = dateOnly(day).subtract(Duration(days: day.weekday - 1));
      final week = await widget.activities.getRange(
        isoDate(monday),
        isoDate(monday.add(const Duration(days: 6))),
      );
      final year = await widget.activities.getRange(
        isoDate(DateTime(day.year)),
        isoDate(DateTime(day.year, 12, 31)),
      );
      if (!mounted) return;
      setState(() {
        _weekHours = (weeklySportSeconds(week)[sport] ?? 0) / 3600;
        _yearKm = yearSportKm(year)[sport] ?? 0;
      });
    } catch (error) {
      debugPrint('PlannedGoalContribution: cannot read activities: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sport = _sport;
    if (sport == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final color = sportColor(widget.event.type, scheme);
    return ListenableBuilder(
      listenable: Listenable.merge([widget.targets, widget.yearGoals]),
      builder: (context, _) {
        final weekTarget = switch (sport) {
          'swim' => widget.targets.swimHours,
          'cycle' => widget.targets.cycleHours,
          _ => widget.targets.runHours,
        };
        final yearGoal = widget.yearGoals.goalFor(sport);
        final sessionH = (widget.event.plannedTime ?? 0) / 3600;
        final sessionKm = (widget.event.plannedDistance ?? 0) / 1000;
        final rows = <Widget>[
          if (weekTarget != null && sessionH > 0)
            _GoalBar(
              key: const ValueKey('goal-week'),
              label: l10n.goalWeekLabel,
              done: _weekHours,
              session: sessionH,
              goal: weekTarget,
              unit: 'h',
              color: color,
              l10n: l10n,
            ),
          if (yearGoal != null && sessionKm > 0)
            _GoalBar(
              key: const ValueKey('goal-year'),
              label: l10n.goalYearLabel,
              done: _yearKm,
              session: sessionKm,
              goal: yearGoal,
              unit: 'km',
              color: color,
              l10n: l10n,
            ),
        ];
        if (rows.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: SectionCard(
            key: const ValueKey('planned-goals'),
            icon: Icons.flag_outlined,
            title: l10n.plannedGoalsTitle,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const SizedBox(height: 14),
                  rows[i],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GoalBar extends StatelessWidget {
  const _GoalBar({
    super.key,
    required this.label,
    required this.done,
    required this.session,
    required this.goal,
    required this.unit,
    required this.color,
    required this.l10n,
  });

  final String label, unit;
  final double done, session, goal;
  final Color color;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final doneF = (done / goal).clamp(0.0, 1.0);
    final sessionF = (session / goal).clamp(0.0, 1.0 - doneF);
    final pct = ((done + session) / goal * 100).round();
    String n(double v) => v.toStringAsFixed(v >= 100 ? 0 : 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            const Spacer(),
            Text(
              '${n(done)} + ${n(session)} / ${n(goal)} $unit',
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                if (doneF > 0)
                  Expanded(
                    flex: (doneF * 1000).round().clamp(1, 1000),
                    child: ColoredBox(
                      color: color,
                      child: const SizedBox.expand(),
                    ),
                  ),
                if (sessionF > 0)
                  Expanded(
                    flex: (sessionF * 1000).round().clamp(1, 1000),
                    child: ColoredBox(
                      color: color.withValues(alpha: 0.4),
                      child: const SizedBox.expand(),
                    ),
                  ),
                Expanded(
                  flex: ((1 - doneF - sessionF) * 1000).round().clamp(0, 1000),
                  child: ColoredBox(
                    color: scheme.surfaceContainerHighest,
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.goalWithSession(pct),
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
