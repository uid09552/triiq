import 'package:material_ui/material_ui.dart';

import '../../data/models/local_activity.dart';
import '../../evaluation/activity_route.dart';
import '../../evaluation/segments.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/charts/line_chart.dart';
import '../../widgets/section_card.dart';
import '../activities/activity_detail_screen.dart';
import '../activities/activity_icons.dart' show formatIsoDate;
import '../activities/route_card.dart';
import '../compare/compare_format.dart' show speedLabel;
import 'segments_screen.dart';

/// One segment: where it is, how the speed over it has gone, and every
/// activity's effort.
class SegmentDetailScreen extends StatelessWidget {
  const SegmentDetailScreen({
    super.key,
    required this.segment,
    required this.number,
    required this.activities,
    this.showTiles = true,
  });

  final FrequentSegment segment;
  final int number;

  /// The activities the efforts belong to, by id.
  final Map<String, LocalActivity> activities;
  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final isRun = segment.sport == SegmentSport.run;
    final type = isRun ? 'Run' : 'Ride';
    final route = ActivityRoute(segment.points);
    final title =
        '${l10n.segName(number)} · ${segmentDistanceLabel(segment.length)}';
    String date(SegmentEffort e) => activities[e.activityId]?.date ?? '';
    final byDate = [...segment.efforts]
      ..sort((a, b) => date(a).compareTo(date(b)));
    final best = segment.efforts.first.seconds;

    return Scaffold(
      appBar: AppBar(title: Text(title, overflow: TextOverflow.ellipsis)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: SizedBox(
                  height: 220,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ExcludeSemantics(
                        child: RouteMap(route: route, showTiles: showTiles),
                      ),
                      Positioned.fill(
                        child: Material(
                          type: MaterialType.transparency,
                          child: InkWell(
                            key: const ValueKey('segment-map'),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => RouteScreen(
                                  title: title,
                                  route: route,
                                  showTiles: showTiles,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                icon: Icons.show_chart,
                title: isRun ? l10n.segChartPace : l10n.segChartSpeed,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.segChartHint, style: muted),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 180,
                      child: MetricLineChart(
                        series: [
                          ChartSeries(
                            label: isRun ? l10n.segPace : l10n.segSpeed,
                            color: DesignData.speed(
                              theme.brightness == Brightness.dark,
                            ),
                            values: [
                              for (final e in byDate) segment.speedOf(e),
                            ],
                            average: false,
                          ),
                        ],
                        labels: [
                          for (final e in byDate) formatIsoDate(date(e)),
                        ],
                        labelEvery: (byDate.length / 3).ceil(),
                        showAverage: false,
                        smooth: false,
                        // Without the unit, which the title carries: a wider axis
                        // label would run into the first date.
                        formatValue: (v) =>
                            speedLabel(v, type).split(' ').first,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SectionCard(
                icon: Icons.format_list_numbered,
                title: l10n.segEffortsTitle,
                child: Column(
                  children: [
                    for (var i = 0; i < segment.efforts.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      _row(context, i, segment.efforts[i], best, type),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(l10n.segTimeNote, style: muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    int i,
    SegmentEffort effort,
    double best,
    String type,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final activity = activities[effort.activityId];
    // With large text the date and the figures don't fit side by side.
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final gap = segmentGapLabel(l10n, effort.seconds, best);
    final align = stacked ? CrossAxisAlignment.start : CrossAxisAlignment.end;
    final textAlign = stacked ? TextAlign.start : TextAlign.end;
    final figures = Column(
      crossAxisAlignment: align,
      children: [
        Text(
          segmentTimeLabel(effort.seconds),
          style: theme.textTheme.titleSmall,
        ),
        Text(
          speedLabel(segment.speedOf(effort), type),
          textAlign: textAlign,
          style: muted,
        ),
        if (i == 0)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              Icon(
                Icons.emoji_events_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              Text(l10n.segBest, style: muted),
            ],
          )
        else if (gap != null)
          Text(gap, textAlign: textAlign, style: muted),
      ],
    );
    return InkWell(
      key: ValueKey('segment-effort-$i'),
      onTap: activity == null
          ? null
          : () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ActivityDetailScreen(activity: activity),
              ),
            ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 32),
                child: Text('${i + 1}', style: theme.textTheme.titleSmall),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(segmentDateLabel(activity?.date ?? '')),
                    Text(
                      activity?.name ?? activity?.type ?? l10n.activityFallback,
                      style: muted,
                    ),
                    if (stacked) figures,
                  ],
                ),
              ),
              if (!stacked) ...[
                const SizedBox(width: 8),
                Flexible(child: figures),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
