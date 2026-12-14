part of 'activity_detail_screen.dart';

/// The curated set of extra numbers worth a tile, built from whichever of
/// [full]'s many fields are actually present for this activity — a swim
/// won't have power, a strength session won't have distance.
///
/// Tiles backed by a stream (distance → speed or pace, heart rate, power)
/// peek on a long press: a histogram of the time spent at each value.
class _StatGrid extends StatelessWidget {
  _StatGrid({
    required this.activity,
    required this.full,
    ActivityStreamsRepository? streams,
  }) : streams = streams ?? ActivityStreamsRepository();

  final LocalActivity activity;
  final Activity full;
  final ActivityStreamsRepository streams;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final sport = canonicalSport(activity.type);

    Widget peek(StatTile tile, StatStream stream, String title) => Peekable(
      key: ValueKey('stat-peek-${stream.name}-${tile.label}'),
      estimatedHeight: 230,
      preview: (context) => StatTilePeek(
        title: title,
        activityId: activity.id,
        stream: stream,
        streams: streams,
        color: tile.color ?? colorScheme.primary,
        pace: sport == 'run',
      ),
      child: tile,
    );

    final tiles = <Widget>[
      if (activity.distance != null && activity.distance! > 0)
        sport == 'swim'
            ? StatTile(
                label: l10n.distanceLabel,
                value: formatDistanceMeters(activity.distance!),
                icon: Icons.straighten_outlined,
                color: colorScheme.primary,
              )
            : peek(
                StatTile(
                  label: l10n.distanceLabel,
                  value: formatDistanceMeters(activity.distance!),
                  icon: Icons.straighten_outlined,
                  color: colorScheme.primary,
                ),
                StatStream.speed,
                sport == 'run' ? l10n.statPeekPace : l10n.statPeekSpeed,
              ),
      if (activity.movingTime != null && activity.movingTime! > 0)
        StatTile(
          label: l10n.durationLabel,
          value: formatDurationSecs(activity.movingTime!),
          icon: Icons.timer_outlined,
          color: colorScheme.tertiary,
        ),
      if (activity.trainingLoad != null)
        StatTile(
          label: l10n.tssSuffix,
          value: '${activity.trainingLoad}',
          icon: Icons.bolt_outlined,
          color: colorScheme.secondary,
        ),
      if (full.totalElevationGain != null && full.totalElevationGain! > 0)
        StatTile(
          label: l10n.elevationGainLabel,
          value: '${full.totalElevationGain!.round()} m',
          icon: Icons.terrain_outlined,
          color: colorScheme.primary,
        ),
      if (full.averageHeartrate != null)
        peek(
          StatTile(
            label: l10n.avgHrLabel,
            value: '${full.averageHeartrate!.round()} bpm',
            icon: Icons.favorite_outline,
            color: colorScheme.error,
          ),
          StatStream.heartrate,
          l10n.statPeekHeartRate,
        ),
      if (full.maxHeartrate != null)
        peek(
          StatTile(
            label: l10n.maxHrLabel,
            value: '${full.maxHeartrate} bpm',
            icon: Icons.favorite,
            color: colorScheme.error,
          ),
          StatStream.heartrate,
          l10n.statPeekHeartRate,
        ),
      if (full.icuWeightedAvgWatts != null)
        peek(
          StatTile(
            label: l10n.avgPowerNpLabel,
            value: '${full.icuWeightedAvgWatts} W',
            icon: Icons.flash_on_outlined,
            color: colorScheme.tertiary,
          ),
          StatStream.power,
          l10n.statPeekPower,
        )
      else if (full.icuAverageWatts != null)
        peek(
          StatTile(
            label: l10n.avgPowerLabel,
            value: '${full.icuAverageWatts} W',
            icon: Icons.flash_on_outlined,
            color: colorScheme.tertiary,
          ),
          StatStream.power,
          l10n.statPeekPower,
        ),
      if (full.calories != null)
        StatTile(
          label: l10n.caloriesLabel,
          value: '${full.calories}',
          icon: Icons.local_fire_department_outlined,
          color: colorScheme.secondary,
        ),
    ];

    if (tiles.isEmpty) return const SizedBox.shrink();

    // Taller tiles as the text grows, so a 200 % font still fits.
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 0.95 / (textScale < 1 ? 1 : textScale),
      children: tiles,
    );
  }
}

/// A simple horizontal-bar "time in zone" chart. Hand-rolled rather than a
/// charting package — it's one bar shape, and this app doesn't use a chart
/// library anywhere else yet.
class _ZoneTimeChart extends StatelessWidget {
  const _ZoneTimeChart({required this.zones});

  final List<(String label, int secs)> zones;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final maxSecs = zones.fold<int>(
      0,
      (max, zone) => zone.$2 > max ? zone.$2 : max,
    );
    if (maxSecs == 0) return const SizedBox.shrink();

    return Column(
      children: [
        for (var i = 0; i < zones.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _ZoneBar(
            label: zones[i].$1,
            secs: zones[i].$2,
            fraction: zones[i].$2 / maxSecs,
            color: colorScheme.primary.withValues(
              alpha: 0.35 + 0.65 * (i + 1) / zones.length,
            ),
          ),
        ],
      ],
    );
  }
}

class _ZoneBar extends StatelessWidget {
  const _ZoneBar({
    required this.label,
    required this.secs,
    required this.fraction,
    required this.color,
  });

  final String label;
  final int secs;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        SizedBox(
          width: 36,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  Container(
                    height: 18,
                    color: colorScheme.surfaceContainerHighest,
                  ),
                  Container(
                    height: 18,
                    width: constraints.maxWidth * fraction.clamp(0.0, 1.0),
                    color: color,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          child: Text(
            formatDurationSecs(secs),
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

enum _Tab { overview, charts }

/// The pinned tab bar under the summary header.
class _TabBarHeader extends SliverPersistentHeaderDelegate {
  _TabBarHeader(this.tabBar, this.background);

  final TabBar tabBar;
  final Color background;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Material(color: background, child: tabBar);

  @override
  bool shouldRebuild(_TabBarHeader old) =>
      old.tabBar != tabBar || old.background != background;
}

/// Name, sport, date and the key figures — what the session was, before
/// any detail.
class _Header extends StatelessWidget {
  const _Header({required this.activity});

  final LocalActivity activity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final figures = <(String, String)>[
      if (activity.movingTime != null)
        (formatDurationSecs(activity.movingTime!), l10n.durationLabel),
      if (activity.distance != null && activity.distance! > 0)
        (formatDistanceMeters(activity.distance!), l10n.distanceLabel),
      if (activity.trainingLoad != null)
        ('${activity.trainingLoad}', l10n.tssSuffix),
    ];
    final accent = sportColor(activity.type, theme.colorScheme);
    return Container(
      key: const ValueKey('activity-header'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: inkDecoration(context),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: DesignColors.onInk.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(color: accent, width: 2),
            ),
            child: Icon(
              activityTypeIcon(activity.type),
              color: DesignColors.onInk,
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.name ?? activity.type ?? l10n.activityFallback,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: DesignColors.onInk,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  [
                    formatIsoDate(activity.date),
                    if (activity.type != null) activity.type!,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: DesignColors.onInk.withValues(alpha: 0.9),
                  ),
                ),
                if (figures.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    key: const ValueKey('activity-figures'),
                    spacing: 20,
                    runSpacing: 6,
                    children: [
                      for (final f in figures)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.$1,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: DesignColors.onInk,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              f.$2,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: DesignColors.onInk.withValues(
                                  alpha: 0.7,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
