import 'package:material_ui/material_ui.dart';

import '../../data/models/local_activity.dart';
import '../../evaluation/activity_route.dart';
import '../../evaluation/performance_curves.dart' show formatPace;
import '../../evaluation/session_evaluator.dart' show sportFamily;
import '../../l10n/app_localizations.dart';
import '../activities/activity_icons.dart';
import '../activities/route_card.dart';
import 'calendar_day_marker.dart';

/// The headline figures of a completed activity, feed style: distance,
/// pace (run, swim) or speed (ride) and time — only those it has.
List<({String label, String value})> activityFeedStats(
  LocalActivity a,
  AppLocalizations l10n,
) {
  final seconds = a.movingTime;
  final meters = a.distance;
  final hasDistance = meters != null && meters > 0;
  final stats = <({String label, String value})>[
    if (hasDistance)
      (label: l10n.distanceLabel, value: formatDistanceMeters(meters)),
  ];
  if (hasDistance && seconds != null && seconds > 0) {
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
  if (seconds != null && seconds > 0) {
    stats.add((label: l10n.durationLabel, value: formatDurationSecs(seconds)));
  }
  return stats;
}

/// A completed activity on the day card the way a feed shows it: sport icon
/// and name, the headline figures in large type and, for an outdoor run or
/// ride, a still map of the route. The map is a bonus — it draws nothing
/// while loading, offline or without a GPS track.
class ActivityFeedTile extends StatefulWidget {
  ActivityFeedTile({
    super.key,
    required this.activity,
    required this.title,
    required this.subtitle,
    this.status,
    ActivityRouteRepository? routes,
    this.showTiles = true,
  }) : routes = routes ?? ActivityRouteRepository();

  final LocalActivity activity;
  final String title;
  final String subtitle;

  /// Trailing indicator, e.g. the performance-trend arrow.
  final Widget? status;
  final ActivityRouteRepository routes;
  final bool showTiles;

  @override
  State<ActivityFeedTile> createState() => _ActivityFeedTileState();
}

class _ActivityFeedTileState extends State<ActivityFeedTile> {
  late final Future<ActivityRoute?> _route = hasRouteMap(widget.activity)
      ? widget.routes
            .load(widget.activity.id)
            .then<ActivityRoute?>((r) => r)
            .catchError((_) => null)
      : Future<ActivityRoute?>.value(null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final accent = sportColor(widget.activity.type, scheme);
    final stats = activityFeedStats(widget.activity, l10n);
    return Padding(
      key: ValueKey('feed-${widget.activity.id}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CalendarDayMarker(
                type: widget.activity.type,
                color: accent,
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.status != null) ...[
                const SizedBox(width: 8),
                widget.status!,
              ],
            ],
          ),
          if (stats.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              key: ValueKey('feed-stats-${widget.activity.id}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in stats)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          s.value,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
          FutureBuilder<ActivityRoute?>(
            future: _route,
            builder: (context, snap) {
              final route = snap.data;
              if (route == null || route.isEmpty) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    key: ValueKey('feed-map-${widget.activity.id}'),
                    height: 150,
                    // A picture: taps go to the activity, scrolling to the list.
                    child: IgnorePointer(
                      child: RouteMap(
                        route: route,
                        showTiles: widget.showTiles,
                        padding: 20,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
