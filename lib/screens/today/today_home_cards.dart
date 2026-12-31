import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/models/local_activity.dart';
import '../../data/models/local_event.dart';
import '../../evaluation/readiness.dart';
import '../../evaluation/readiness_service.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../../util/dates.dart';
import '../../widgets/gauge_ring.dart';
import '../activities/activity_icons.dart';
import '../settings/weekly_targets_settings.dart';
import 'readiness_card.dart';
import 'today_hero_card.dart' show describePlanned;
import 'week_goal_sheet.dart';
import 'weekly_targets_row.dart';

/// The small capitals title of a home card.
class HomeOverline extends StatelessWidget {
  const HomeOverline(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }
}

Card _homeCard({
  required Key key,
  required Widget child,
  VoidCallback? onLongPress,
}) {
  Widget body = Padding(
    padding: const EdgeInsets.all(DesignSpace.s16),
    child: child,
  );
  if (onLongPress != null) {
    body = InkWell(onLongPress: onLongPress, child: body);
  }
  return Card(
    key: key,
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: body,
  );
}

String _duration(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  return h > 0 ? '${h}h ${m.toString().padLeft(2, '0')}m' : '${m}m';
}

/// The week against its time goal. The goal is the sum of the athlete's
/// weekly targets, else the week's planned time.
class WeekGoal {
  const WeekGoal({
    required this.doneSeconds,
    required this.goalSeconds,
    required this.targetDays,
    required this.doneDays,
    required this.dueSeconds,
  });

  factory WeekGoal.from({
    required DateTime today,
    required List<LocalActivity> activities,
    required List<LocalEvent> events,
    required WeeklyTargetsSettings targets,
  }) {
    final training = events.where((e) => e.isTraining).toList();
    final useTargets = targets.showOnToday && targets.hasAnyTarget;
    final int goal;
    final int done;
    if (useTargets) {
      // Only the sports that have a target count towards it.
      final seconds = weeklySportSeconds(activities);
      var g = 0.0;
      var d = 0;
      for (final (key, hours) in [
        ('swim', targets.swimHours),
        ('cycle', targets.cycleHours),
        ('run', targets.runHours),
      ]) {
        if (hours == null) continue;
        g += hours * 3600;
        d += seconds[key] ?? 0;
      }
      goal = g.round();
      done = d;
    } else {
      goal = training.fold(0, (s, e) => s + (e.plannedTime ?? 0));
      done = activities.fold(0, (s, a) => s + (a.movingTime ?? 0));
    }
    final planned = {for (final e in training) e.date};
    final active = {for (final a in activities) a.date};
    // What should be done by yesterday: by plan, else spread evenly.
    final iso = isoDate(today);
    final plannedTotal = training.fold(0, (s, e) => s + (e.plannedTime ?? 0));
    final plannedDue = training
        .where((e) => e.date.compareTo(iso) < 0)
        .fold(0, (s, e) => s + (e.plannedTime ?? 0));
    final share = plannedTotal > 0
        ? plannedDue / plannedTotal
        : (today.weekday - 1) / 7;
    return WeekGoal(
      doneSeconds: done,
      goalSeconds: goal,
      targetDays: planned.length,
      doneDays: planned.where(active.contains).length,
      dueSeconds: (goal * share).round(),
    );
  }

  final int doneSeconds;
  final int goalSeconds;

  /// Days with a planned session, and those of them with an activity.
  final int targetDays;
  final int doneDays;
  final int dueSeconds;

  double get progress => goalSeconds > 0 ? doneSeconds / goalSeconds : 0;
  bool get onTrack => doneSeconds >= dueSeconds;
}

class WeekGoalsCard extends StatelessWidget {
  const WeekGoalsCard({
    super.key,
    required this.today,
    required this.weekActivities,
    required this.weekEvents,
    this.readiness,
    this.onExplainReadiness,
    this.targets,
  });

  final DateTime today;
  final List<LocalActivity> weekActivities;
  final List<LocalEvent> weekEvents;
  final ReadinessReport? readiness;
  final VoidCallback? onExplainReadiness;
  final WeeklyTargetsSettings? targets;

  @override
  Widget build(BuildContext context) {
    final settings = targets ?? WeeklyTargetsSettings.instance;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final goal = WeekGoal.from(
          today: today,
          activities: weekActivities,
          events: weekEvents,
          targets: settings,
        );
        final hasGoal = goal.goalSeconds > 0;
        final percent = (goal.progress * 100).round();
        final muted = theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        );
        final strong = theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        );
        String hours(int s) => (s / 3600).toStringAsFixed(1);

        final ring = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GaugeRing(
              progress: goal.progress,
              color: scheme.primary,
              size: 112,
              strokeWidth: 9,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  hasGoal ? '$percent%' : '—',
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ),
            const SizedBox(height: DesignSpace.s8),
            Text(
              hasGoal
                  ? '${hours(goal.doneSeconds)} / ${hours(goal.goalSeconds)} h'
                  : '${hours(goal.doneSeconds)} h',
              style: muted,
            ),
          ],
        );

        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hasGoal
                  ? l10n.homeWeeklyGoal(hours(goal.goalSeconds))
                  : l10n.homeNoWeeklyGoal,
              style: strong,
            ),
            Text(
              !hasGoal
                  ? l10n.homeCompleted(_duration(goal.doneSeconds))
                  : goal.doneSeconds >= goal.goalSeconds
                  ? '${l10n.homeCompleted(_duration(goal.doneSeconds))} · '
                        '${l10n.homeGoalReached}'
                  : '${l10n.homeCompleted(_duration(goal.doneSeconds))} · '
                        '${l10n.homeToGo(_duration(goal.goalSeconds - goal.doneSeconds))}',
              style: muted,
            ),
            if (goal.targetDays > 0) ...[
              const SizedBox(height: DesignSpace.s12),
              Text(l10n.homeTrainingDays, style: strong),
              Text(
                l10n.homeTargetDays(goal.doneDays, goal.targetDays),
                style: muted,
              ),
              const SizedBox(height: DesignSpace.s4),
              ExcludeSemantics(
                child: Wrap(
                  spacing: DesignSpace.s4,
                  runSpacing: DesignSpace.s4,
                  children: [
                    for (var i = 0; i < goal.targetDays; i++)
                      Icon(
                        i < goal.doneDays
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        size: 20,
                        color: i < goal.doneDays
                            ? scheme.primary
                            : scheme.outline,
                      ),
                  ],
                ),
              ),
            ],
            if (hasGoal) ...[
              const SizedBox(height: DesignSpace.s12),
              ClipRRect(
                borderRadius: BorderRadius.circular(DesignRadius.hairline),
                child: LinearProgressIndicator(
                  value: goal.progress.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: DesignSpace.s4),
              Text(
                '${l10n.homePercentReached(percent)} · '
                '${goal.onTrack ? l10n.homeOnTrack : l10n.homeBehind}',
                style: muted,
              ),
            ],
            ..._readinessPill(context, l10n),
          ],
        );

        // Large text needs the whole width: the ring moves on top.
        final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
        return _homeCard(
          key: const ValueKey('week-goals-card'),
          // Press and hold: the progress towards the goal as graphs.
          onLongPress: () => showWeekGoalSheet(
            context,
            today: today,
            weekActivities: weekActivities,
            weekEvents: weekEvents,
            targets: settings,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeOverline(l10n.homeWeekGoalsTitle),
              const SizedBox(height: DesignSpace.s12),
              if (stacked) ...[
                Center(child: ring),
                const SizedBox(height: DesignSpace.s12),
                details,
              ] else
                Row(
                  children: [
                    ring,
                    const SizedBox(width: DesignSpace.s16),
                    Expanded(child: details),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _readinessPill(BuildContext context, AppLocalizations l10n) {
    final r = readiness?.readiness;
    if (r == null || r.dataState == ReadinessDataState.noData) return const [];
    final scheme = Theme.of(context).colorScheme;
    final complete = r.dataState == ReadinessDataState.complete;
    final color = complete
        ? readinessColor(scheme, r.level)
        : scheme.onSurfaceVariant;
    final score = complete ? readinessScore(r) : null;
    final text = !complete
        ? l10n.todayWaitingForWatch
        : [
            if (score != null) '$score',
            readinessLevelLabel(l10n, r.level),
          ].join(' · ');
    return [
      const SizedBox(height: DesignSpace.s12),
      ActionChip(
        key: const ValueKey('home-readiness'),
        avatar: Icon(Icons.speed_outlined, size: 18, color: color),
        label: Text('${l10n.readinessTitle}: $text'),
        labelStyle: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color),
        side: BorderSide(color: color),
        onPressed: onExplainReadiness,
      ),
    ];
  }
}

/// The most recent activity, with its way into the analysis.
class LatestActivityCard extends StatelessWidget {
  const LatestActivityCard({
    super.key,
    required this.activity,
    required this.today,
    required this.todayCount,
    required this.onOpen,
  });

  final LocalActivity activity;
  final DateTime today;

  /// Activities logged today.
  final int todayCount;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final a = activity;

    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final day = a.date == isoDate(today)
        ? l10n.navToday
        : a.date == isoDate(yesterday)
        ? l10n.homeYesterday
        : DateFormat.MMMEd(locale).format(DateTime.parse(a.date));
    final distance = a.distance ?? 0;
    final figures = [
      if ((a.movingTime ?? 0) > 0) _duration(a.movingTime!),
      if (distance > 0)
        a.type == 'Swim' || distance < 1000
            ? '${distance.round()} m'
            : '${(distance / 1000).toStringAsFixed(1)} km',
      if (a.trainingLoad != null) '${a.trainingLoad} ${l10n.tssSuffix}',
    ].join(' · ');
    final start = DateTime.tryParse('${a.raw['start_date_local'] ?? ''}');
    final intensity = (a.raw['icu_intensity'] as num?)?.toDouble();
    final meta = [
      if (todayCount > 0) l10n.homeLoggedToday(todayCount),
      if (start != null) DateFormat.jm(locale).format(start),
      if (intensity != null)
        intensity < 75
            ? l10n.homeEffortEasy
            : intensity < 90
            ? l10n.homeEffortModerate
            : l10n.homeEffortHard,
    ].join(' · ');

    return _homeCard(
      key: const ValueKey('latest-activity-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeOverline('${l10n.homeLatestActivity} · $day'),
          const SizedBox(height: DesignSpace.s8),
          Row(
            children: [
              Icon(activityTypeIcon(a.type), color: sportColor(a.type, scheme)),
              const SizedBox(width: DesignSpace.s8),
              Expanded(
                child: Text(
                  a.name ?? a.type ?? l10n.activityFallback,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          if (figures.isNotEmpty) ...[
            const SizedBox(height: DesignSpace.s4),
            Text(figures, style: theme.textTheme.titleMedium),
          ],
          if (meta.isNotEmpty)
            Text(
              meta,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          const Divider(height: DesignSpace.s24),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('latest-activity-open'),
              onPressed: onOpen,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: Text(l10n.homeViewAnalysis),
            ),
          ),
        ],
      ),
    );
  }
}

/// The next planned sessions after today, one line each.
class UpcomingCard extends StatelessWidget {
  const UpcomingCard({
    super.key,
    required this.events,
    required this.today,
    required this.onOpen,
    required this.onOpenCalendar,
  });

  final List<LocalEvent> events;
  final DateTime today;
  final ValueChanged<LocalEvent> onOpen;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final tomorrow = isoDate(DateTime(today.year, today.month, today.day + 1));

    Widget row({
      required Key key,
      required IconData icon,
      required Color color,
      required String text,
      required VoidCallback onTap,
    }) => InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(DesignRadius.panel),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: DesignSpace.s8),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );

    return _homeCard(
      key: const ValueKey('upcoming-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeOverline(l10n.homeUpcoming),
          const SizedBox(height: DesignSpace.s4),
          for (final e in events)
            row(
              key: ValueKey('upcoming-${e.id}'),
              icon: activityTypeIcon(e.type),
              color: sportColor(e.type, scheme),
              text:
                  '${e.date == tomorrow ? l10n.homeTomorrow : DateFormat.EEEE(locale).format(DateTime.parse(e.date))}: '
                  '${describePlanned(l10n, e)}',
              onTap: () => onOpen(e),
            ),
          if (events.isEmpty)
            row(
              key: const ValueKey('upcoming-empty'),
              icon: Icons.event_outlined,
              color: scheme.onSurfaceVariant,
              text: l10n.homeNothingUpcoming,
              onTap: onOpenCalendar,
            ),
        ],
      ),
    );
  }
}
