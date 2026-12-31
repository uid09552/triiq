import 'dart:math' as math;

import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/models/local_activity.dart';
import '../../data/models/local_event.dart';
import '../../data/planned_items.dart';
import '../../data/repositories/activities_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../../util/dates.dart';
import '../activities/activity_icons.dart';
import '../calendar/calendar_level.dart' show isoWeekNumber;
import '../settings/weekly_targets_settings.dart';
import 'today_home_cards.dart' show WeekGoal;
import 'weekly_targets_row.dart' show weeklySportSeconds;

/// Past activities and planned sessions between two dates.
typedef GoalHistoryLoader =
    Future<(List<LocalActivity>, List<LocalEvent>)> Function(
      DateTime oldest,
      DateTime newest,
    );

Future<(List<LocalActivity>, List<LocalEvent>)> _fromCache(
  DateTime oldest,
  DateTime newest,
) async => (
  await ActivitiesRepository().getRange(isoDate(oldest), isoDate(newest)),
  await PlannedItemsRepository().getRange(isoDate(oldest), isoDate(newest)),
);

/// How the weekly goal is going: this week's build-up against the goal pace,
/// each sport against its target, and how far the last weeks got.
Future<void> showWeekGoalSheet(
  BuildContext context, {
  required DateTime today,
  required List<LocalActivity> weekActivities,
  required List<LocalEvent> weekEvents,
  required WeeklyTargetsSettings targets,
  GoalHistoryLoader load = _fromCache,
}) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => _WeekGoalSheet(
    today: today,
    weekActivities: weekActivities,
    weekEvents: weekEvents,
    targets: targets,
    load: load,
  ),
);

class _WeekGoalSheet extends StatefulWidget {
  const _WeekGoalSheet({
    required this.today,
    required this.weekActivities,
    required this.weekEvents,
    required this.targets,
    required this.load,
  });

  final DateTime today;
  final List<LocalActivity> weekActivities;
  final List<LocalEvent> weekEvents;
  final WeeklyTargetsSettings targets;
  final GoalHistoryLoader load;

  @override
  State<_WeekGoalSheet> createState() => _WeekGoalSheetState();
}

class _WeekGoalSheetState extends State<_WeekGoalSheet> {
  static const _weeks = 8;

  /// Oldest first, ending with this week; null while loading.
  List<(DateTime, WeekGoal)>? _history;

  DateTime get _monday => startOfWeek(widget.today);

  static DateTime _plus(DateTime d, int days) =>
      DateTime(d.year, d.month, d.day + days);

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    try {
      final oldest = _plus(_monday, -7 * (_weeks - 1));
      final (activities, events) = await widget.load(
        oldest,
        _plus(_monday, -1),
      );
      bool within(String date, DateTime from) =>
          date.compareTo(isoDate(from)) >= 0 &&
          date.compareTo(isoDate(_plus(from, 6))) <= 0;
      final history = [
        for (var i = 0; i < _weeks - 1; i++)
          () {
            final monday = _plus(oldest, 7 * i);
            return (
              monday,
              WeekGoal.from(
                today: _plus(monday, 6),
                activities: [
                  for (final a in activities)
                    if (within(a.date, monday)) a,
                ],
                events: [
                  for (final e in events)
                    if (within(e.date, monday)) e,
                ],
                targets: widget.targets,
              ),
            );
          }(),
        (_monday, _current),
      ];
      if (mounted) setState(() => _history = history);
    } catch (error) {
      debugPrint('WeekGoalSheet: cannot read history: $error');
      if (mounted) setState(() => _history = [(_monday, _current)]);
    }
  }

  WeekGoal get _current => WeekGoal.from(
    today: widget.today,
    activities: widget.weekActivities,
    events: widget.weekEvents,
    targets: widget.targets,
  );

  bool get _useTargets =>
      widget.targets.showOnToday && widget.targets.hasAnyTarget;

  /// Hours done by the end of each day up to today.
  List<double> _doneByDay() {
    final counted = {
      if (widget.targets.swimHours != null) 'swim',
      if (widget.targets.cycleHours != null) 'cycle',
      if (widget.targets.runHours != null) 'run',
    };
    var seconds = 0;
    return [
      for (var i = 0; i < widget.today.weekday; i++)
        () {
          final day = isoDate(_plus(_monday, i));
          for (final a in widget.weekActivities) {
            if (a.date != day) continue;
            if (_useTargets && !counted.contains(canonicalSport(a.type))) {
              continue;
            }
            seconds += a.movingTime ?? 0;
          }
          return seconds / 3600;
        }(),
    ];
  }

  /// Where the week should stand after each day: by the plan, else evenly.
  List<double> _pace(double goal) {
    final planned = [
      for (var i = 0; i < 7; i++)
        widget.weekEvents
            .where((e) => e.isTraining && e.date == isoDate(_plus(_monday, i)))
            .fold<int>(0, (s, e) => s + (e.plannedTime ?? 0)),
    ];
    final total = planned.fold<int>(0, (s, v) => s + v);
    var sum = 0;
    return [
      for (var i = 0; i < 7; i++)
        total > 0 ? goal * (sum += planned[i]) / total : goal * (i + 1) / 7,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final current = _current;
    final goal = current.goalSeconds / 3600;
    final done = current.doneSeconds / 3600;
    String h(double v) => v.toStringAsFixed(1);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(
        top: DesignSpace.s24,
        bottom: DesignSpace.s8,
      ),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    final doneByDay = _doneByDay();
    final pace = goal > 0 ? _pace(goal) : const <double>[];
    final seconds = weeklySportSeconds(widget.weekActivities);
    final history = _history;

    return SingleChildScrollView(
      key: const ValueKey('week-goal-sheet'),
      padding: const EdgeInsets.fromLTRB(
        DesignSpace.s16,
        0,
        DesignSpace.s16,
        DesignSpace.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.homeWeekGoalsTitle, style: theme.textTheme.titleLarge),
          Text(
            goal > 0
                ? '${h(done)} / ${h(goal)} h · '
                      '${l10n.homePercentReached((current.progress * 100).round())}'
                : l10n.homeNoWeeklyGoal,
            style: muted,
          ),
          heading(l10n.goalThisWeek),
          Semantics(
            label:
                '${l10n.goalThisWeek}: ${l10n.goalDone} ${h(done)} h'
                '${pace.isEmpty ? '' : ', ${l10n.goalPace} ${h(pace[widget.today.weekday - 1])} h'}',
            excludeSemantics: true,
            child: SizedBox(
              height: 160,
              child: CustomPaint(
                key: const ValueKey('goal-pace-chart'),
                size: Size.infinite,
                painter: _PacePainter(
                  done: doneByDay,
                  pace: pace,
                  days: [
                    for (var i = 0; i < 7; i++)
                      DateFormat.E(locale).format(_plus(_monday, i)),
                  ],
                  line: scheme.onSurface,
                  muted: scheme.onSurfaceVariant,
                  grid: scheme.outlineVariant,
                  surface: scheme.surface,
                  style: theme.textTheme.labelSmall!,
                  scaler: MediaQuery.textScalerOf(context),
                ),
              ),
            ),
          ),
          const SizedBox(height: DesignSpace.s4),
          Wrap(
            spacing: DesignSpace.s16,
            children: [
              Text('— ${l10n.goalDone} ${h(done)} h', style: muted),
              if (pace.isNotEmpty)
                Text('- - ${l10n.goalPace} ${h(goal)} h', style: muted),
            ],
          ),
          if (_useTargets) ...[
            heading(l10n.goalBySport),
            for (final (key, target, label, type) in [
              ('swim', widget.targets.swimHours, l10n.sportSwim, 'Swim'),
              ('cycle', widget.targets.cycleHours, l10n.sportRide, 'Ride'),
              ('run', widget.targets.runHours, l10n.sportRun, 'Run'),
            ])
              if (target != null)
                Padding(
                  key: ValueKey('goal-sport-$key'),
                  padding: const EdgeInsets.only(bottom: DesignSpace.s12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '$label · ${h((seconds[key] ?? 0) / 3600)} / '
                        '${h(target)} h · '
                        '${((seconds[key] ?? 0) / 36 / target).round()}%',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: DesignSpace.s4),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          DesignRadius.hairline,
                        ),
                        child: LinearProgressIndicator(
                          value: ((seconds[key] ?? 0) / 3600 / target).clamp(
                            0.0,
                            1.0,
                          ),
                          minHeight: 8,
                          color: sportColor(type, scheme),
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
          ],
          heading(l10n.goalHistory(_weeks)),
          if (history == null)
            const SizedBox(
              height: 144,
              child: Center(child: CircularProgressIndicator()),
            )
          else
            _historyColumns(context, history),
          if (_useTargets) Text(l10n.goalHistoryNote, style: muted),
        ],
      ),
    );
  }

  /// One column per week: the share of its goal, a line at 100 %.
  Widget _historyColumns(
    BuildContext context,
    List<(DateTime, WeekGoal)> weeks,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    const height = 112.0;
    final top = weeks.fold(1.0, (m, w) => math.max(m, w.$2.progress));
    final label = theme.textTheme.labelSmall;
    return Row(
      key: const ValueKey('goal-history'),
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (monday, week) in weeks)
          Expanded(
            child: Semantics(
              label:
                  '${l10n.calBreadcrumbWeek(isoWeekNumber(monday))}: '
                  '${week.goalSeconds > 0 ? '${(week.progress * 100).round()}%' : l10n.homeNoWeeklyGoal}',
              excludeSemantics: true,
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      week.goalSeconds > 0
                          ? '${(week.progress * 100).round()}%'
                          : '–',
                      style: label,
                    ),
                  ),
                  SizedBox(
                    height: height,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        FractionallySizedBox(
                          heightFactor: (week.progress / top).clamp(0.0, 1.0),
                          widthFactor: 0.6,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: week.progress >= 1
                                  ? DesignColors.success
                                  : scheme.outline,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(DesignRadius.tag),
                              ),
                            ),
                            child: const SizedBox.expand(),
                          ),
                        ),
                        // The goal.
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: height / top - 1,
                          child: Container(
                            height: 1,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${isoWeekNumber(monday)}',
                      style: label?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Cumulative hours: done (solid, up to today) against the goal pace
/// (dashed, the whole week) on one scale.
class _PacePainter extends CustomPainter {
  const _PacePainter({
    required this.done,
    required this.pace,
    required this.days,
    required this.line,
    required this.muted,
    required this.grid,
    required this.surface,
    required this.style,
    required this.scaler,
  });

  final List<double> done;
  final List<double> pace;
  final List<String> days;
  final Color line;
  final Color muted;
  final Color grid;
  final Color surface;
  final TextStyle style;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final top = [...done, ...pace].fold(1.0, math.max);
    TextPainter text(String s) => TextPainter(
      text: TextSpan(
        text: s,
        style: style.copyWith(color: muted),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final axis = text(days.first).height + 4;
    final plot = size.height - axis;
    final step = size.width / 7;
    Offset point(int day, double hours) =>
        Offset(step * (day + 0.5), plot - hours / top * (plot - 8));

    final gridLine = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final y in [plot, point(0, top / 2).dy, point(0, top).dy]) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridLine);
    }
    for (var i = 0; i < 7; i++) {
      final label = text(days[i]);
      if (label.width <= step) {
        label.paint(
          canvas,
          Offset(step * (i + 0.5) - label.width / 2, plot + 4),
        );
      }
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    if (pace.isNotEmpty) {
      final path = Path()
        ..moveTo(point(0, pace.first).dx, point(0, pace.first).dy);
      for (var i = 1; i < pace.length; i++) {
        path.lineTo(point(i, pace[i]).dx, point(i, pace[i]).dy);
      }
      for (final metric in path.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 8) {
          canvas.drawPath(metric.extractPath(d, d + 4), stroke..color = muted);
        }
      }
    }
    if (done.isNotEmpty) {
      stroke.color = line;
      for (var i = 1; i < done.length; i++) {
        canvas.drawLine(point(i - 1, done[i - 1]), point(i, done[i]), stroke);
      }
      final end = point(done.length - 1, done.last);
      canvas.drawCircle(end, 6, Paint()..color = surface);
      canvas.drawCircle(end, 4, Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_PacePainter old) => true;
}
