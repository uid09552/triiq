import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../../data/models/local_activity.dart';
import '../../data/models/local_event.dart';
import '../../evaluation/activity_route.dart';
import '../../evaluation/compare.dart' show isComparable;
import '../../evaluation/performance_curves.dart' show formatPace;
import '../../evaluation/session_evaluator.dart' show sportFamily;
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../activities/activity_detail_screen.dart';
import '../activities/activity_icons.dart';
import '../activities/feel_dialog.dart';
import '../activities/planned_workout_actions.dart';
import '../activities/planned_workout_detail_screen.dart';
import '../activities/route_card.dart';
import '../compare/compare_screen.dart';
import '../plan/plan_session_sheet.dart';
import 'calendar_drag.dart';
import 'calendar_moves.dart';
import 'performance_trend_icon.dart';

typedef SessionStat = ({String label, String value});

/// The figures of a completed activity: duration, distance, then pace (run,
/// swim) or speed (ride) — only those it has; the load when it has no
/// distance.
List<SessionStat> activityStats(LocalActivity a, AppLocalizations l10n) {
  final seconds = a.movingTime;
  final meters = a.distance;
  final hasDistance = meters != null && meters > 0;
  final timed = seconds != null && seconds > 0;
  final stats = <SessionStat>[
    if (timed) (label: l10n.durationLabel, value: formatDurationSecs(seconds)),
    if (hasDistance)
      (label: l10n.distanceLabel, value: formatDistanceMeters(meters)),
  ];
  if (hasDistance && timed) {
    final speed = meters / seconds;
    switch (sportFamily(a.type)) {
      case 'run':
        stats.add((
          label: l10n.feedPaceLabel,
          value: '${formatPace(speed, per: 1000)} /km',
        ));
      case 'swim':
        stats.add((
          label: l10n.feedPaceLabel,
          value: '${formatPace(speed, per: 100)} /100 m',
        ));
      case 'ride':
        stats.add((
          label: l10n.feedSpeedLabel,
          value: '${(speed * 3.6).toStringAsFixed(1)} km/h',
        ));
    }
  }
  if (!hasDistance && a.trainingLoad != null) {
    stats.add((label: l10n.calDayStatsLoad, value: '${a.trainingLoad}'));
  }
  return stats;
}

List<SessionStat> plannedStats(LocalEvent e, AppLocalizations l10n) => [
  if ((e.plannedTime ?? 0) > 0)
    (label: l10n.durationLabel, value: formatDurationSecs(e.plannedTime!)),
  if (e.plannedLoad != null)
    (label: l10n.calDayStatsLoad, value: '${e.plannedLoad}'),
  if ((e.plannedDistance ?? 0) > 0)
    (
      label: l10n.distanceLabel,
      value: formatDistanceMeters(e.plannedDistance!),
    ),
];

/// One session as a card: a bar and icon in the sport's colour, name, time
/// and figures. A done session has a check, a planned one a dashed border.
///
/// Tap opens it. A planned card swipes left to delete and is dragged to move
/// it; a done card swipes right for "How did it feel?".
class SessionCard extends StatelessWidget {
  SessionCard.done(
    LocalActivity this.activity, {
    this.showMap = false,
    this.routes,
  }) : event = null,
       covered = false,
       mover = null,
       onMove = null,
       super(key: ValueKey('session-${activity.id}'));

  SessionCard.planned(
    LocalEvent this.event, {
    required this.covered,
    this.mover,
    this.onMove,
  }) : activity = null,
       showMap = false,
       routes = null,
       super(
         key: ValueKey(
           event.isPlanSession
               ? 'plan-session-${event.planSessionId}'
               : 'session-${event.id}',
         ),
       );

  final LocalActivity? activity;
  final LocalEvent? event;

  /// A done activity of the same sport on that day.
  final bool covered;
  final CalendarMover? mover;
  final void Function(LocalEvent event)? onMove;

  /// A still map of an outdoor run's or ride's route, for the selected day
  /// only so a week doesn't load every track.
  final bool showMap;
  final ActivityRouteRepository? routes;

  String? _time(AppLocalizations l10n) {
    final a = activity;
    if (a == null) {
      return event!.isPlanSession ? l10n.planSessionBadge : null;
    }
    final start = a.raw['start_date_local'] as String? ?? '';
    return start.length >= 16 ? start.substring(11, 16) : null;
  }

  void _open(BuildContext context) {
    final a = activity;
    if (a != null) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ActivityDetailScreen(activity: a)),
      );
    } else if (event!.isPlanSession) {
      showPlanSessionSheetForEvent(context, event!);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PlannedWorkoutDetailScreen(event: event!),
        ),
      );
    }
  }

  void _feel(BuildContext context) =>
      showFeelDialog(context, date: activity!.date);

  void _compare(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CompareScreen(initialActivity: activity),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final a = activity;
    final e = event;
    final type = a?.type ?? e?.type;
    final color = sportColor(type, scheme);
    final id = a?.id ?? e!.id;
    final title = a != null
        ? a.name ?? a.type ?? l10n.activityFallback
        : plannedWorkoutTitle(l10n, e!);
    final time = _time(l10n);
    final stats = a != null ? activityStats(a, l10n) : plannedStats(e!, l10n);
    final canDelete = e != null && canDeletePlannedWorkout(e);
    final delete = canDelete
        ? () => deletePlannedWorkoutWithUndo(context, e)
        : null;
    final move = e != null && onMove != null ? () => onMove!(e) : null;
    final menu = <(String, String, VoidCallback)>[
      if (move != null) ('move-$id', l10n.calMoveTo, move),
      if (delete != null) ('delete-$id', l10n.deleteTooltip, delete),
      if (a != null) ('feel-$id', l10n.feelDialogTitle, () => _feel(context)),
      if (a != null && isComparable(a))
        ('compare-$id', l10n.cmpCompareWith, () => _compare(context)),
    ];

    final head = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(DesignRadius.panel),
              ),
              child: Icon(activityTypeIcon(type), color: color),
            ),
            if (a != null || covered)
              Positioned(
                right: -4,
                bottom: -4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    key: ValueKey(a != null ? 'done-badge' : 'planned-done'),
                    size: 16,
                    color: DesignColors.success,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: DesignSpace.s12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              Wrap(
                spacing: DesignSpace.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (time != null)
                    Text(
                      time,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (e != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignSpace.s8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(DesignRadius.tag),
                      ),
                      child: Text(
                        l10n.plannedStatus,
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  if (e != null && e.isPlanSession)
                    Tooltip(
                      message: e.planSessionSent
                          ? l10n.planSessionSent
                          : l10n.planSessionLocalOnly,
                      child: Icon(
                        e.planSessionSent
                            ? Icons.cloud_done_outlined
                            : Icons.cloud_off_outlined,
                        size: 16,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (a != null)
          PerformanceTrendIcon(key: ValueKey('trend-${a.id}'), activity: a),
        if (menu.isNotEmpty)
          PopupMenuButton<VoidCallback>(
            key: ValueKey('card-menu-$id'),
            iconSize: 20,
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              for (final (key, label, action) in menu)
                PopupMenuItem(
                  key: ValueKey(key),
                  value: action,
                  child: Text(label),
                ),
            ],
          ),
      ],
    );

    Widget card = Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(DesignRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context),
        child: CustomPaint(
          foregroundPainter: _CardEdge(
            bar: color,
            border: scheme.outlineVariant,
            dashed: e != null,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignSpace.s12,
              DesignSpace.s8,
              DesignSpace.s4,
              DesignSpace.s12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                head,
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: DesignSpace.s8),
                  _Stats(stats, key: ValueKey('stats-$id')),
                ],
                if (showMap && a != null && hasRouteMap(a))
                  _RouteThumb(activity: a, routes: routes),
              ],
            ),
          ),
        ),
      ),
    );
    if (e != null && mover != null) {
      card = PlannedDragSource(event: e, mover: mover, child: card);
    }
    if (delete != null || a != null) {
      card = Dismissible(
        key: ValueKey('swipe-$id'),
        direction: a != null
            ? DismissDirection.startToEnd
            : DismissDirection.endToStart,
        background: _swipeBackground(
          a != null ? scheme.primary : scheme.error,
          a != null ? Icons.mood : Icons.delete_outline,
          a != null ? l10n.feelDialogTitle : l10n.deleteTooltip,
          a != null ? Alignment.centerLeft : Alignment.centerRight,
        ),
        // The card never stays dismissed here: deleting hides it through the
        // pending deletes (with Undo), the feel dialog leaves it be.
        confirmDismiss: (_) async {
          a != null ? _feel(context) : delete!();
          return false;
        },
        child: card,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignSpace.s8),
      child: Semantics(
        customSemanticsActions: {
          for (final (_, label, action) in menu)
            CustomSemanticsAction(label: label): action,
        },
        child: card,
      ),
    );
  }

  Widget _swipeBackground(
    Color color,
    IconData icon,
    String label,
    Alignment align,
  ) => Container(
    color: color,
    alignment: align,
    padding: const EdgeInsets.symmetric(horizontal: DesignSpace.s16),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: DesignColors.onInk, size: 20),
        const SizedBox(width: DesignSpace.s8),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              color: DesignColors.onInk,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

/// The route as a picture: it draws nothing while loading, offline or
/// without a GPS track, and taps still open the activity.
class _RouteThumb extends StatefulWidget {
  const _RouteThumb({required this.activity, this.routes});

  final LocalActivity activity;
  final ActivityRouteRepository? routes;

  @override
  State<_RouteThumb> createState() => _RouteThumbState();
}

class _RouteThumbState extends State<_RouteThumb> {
  late final Future<ActivityRoute?> _route =
      (widget.routes ?? ActivityRouteRepository())
          .load(widget.activity.id)
          .then<ActivityRoute?>((r) => r)
          .catchError((_) => null);

  @override
  Widget build(BuildContext context) => FutureBuilder<ActivityRoute?>(
    future: _route,
    builder: (context, snap) {
      final route = snap.data;
      if (route == null || route.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(
          top: DesignSpace.s12,
          right: DesignSpace.s8,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(DesignRadius.panel),
          child: SizedBox(
            key: ValueKey('card-map-${widget.activity.id}'),
            height: 120,
            child: IgnorePointer(child: RouteMap(route: route, padding: 16)),
          ),
        ),
      );
    },
  );
}

class _Stats extends StatelessWidget {
  const _Stats(this.stats, {super.key});

  final List<SessionStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) => Wrap(
        runSpacing: DesignSpace.s8,
        children: [
          for (final s in stats)
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: box.maxWidth / 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.label.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    s.value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The card's 1 px border (dashed while only planned) and the sport's bar.
class _CardEdge extends CustomPainter {
  const _CardEdge({
    required this.bar,
    required this.border,
    required this.dashed,
  });

  final Color bar;
  final Color border;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Rect.fromLTWH(0, 0, 4, size.height), Paint()..color = bar);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = border;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(DesignRadius.card),
        ),
      );
    if (!dashed) {
      canvas.drawPath(outline, line);
      return;
    }
    for (final metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 8) {
        canvas.drawPath(metric.extractPath(d, d + 4), line);
      }
    }
  }

  @override
  bool shouldRepaint(_CardEdge old) =>
      old.bar != bar || old.border != border || old.dashed != dashed;
}
