import 'package:material_ui/material_ui.dart';

import '../../data/models/local_activity.dart';
import '../../diagnostics/error_log.dart';
import '../../evaluation/activity_route.dart';
import '../../evaluation/segment_service.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/section_card.dart';
import '../statistics/segment_detail_screen.dart';
import '../statistics/segments_screen.dart';

/// The frequent segments this activity is on (at most two), with its time and
/// place on each. Draws nothing while loading, on failure or without any.
/// Only tracks already on the device are compared, apart from this
/// activity's own.
class ActivitySegmentsCard extends StatefulWidget {
  const ActivitySegmentsCard({
    super.key,
    required this.activity,
    required this.service,
    required this.routes,
    this.showTiles = true,
  });

  final LocalActivity activity;
  final SegmentService service;
  final ActivityRouteRepository routes;
  final bool showTiles;

  @override
  State<ActivitySegmentsCard> createState() => _ActivitySegmentsCardState();
}

class _ActivitySegmentsCardState extends State<ActivitySegmentsCard> {
  late final Future<SegmentsResult?> _future = _load();

  Future<SegmentsResult?> _load() async {
    if (!hasRouteMap(widget.activity)) return null;
    try {
      final route = await widget.routes.load(widget.activity.id);
      if (route.isEmpty) return null;
      return await widget.service.load(fetchMissing: false);
    } catch (error, stack) {
      logCaught('segments', error, stack);
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return FutureBuilder<SegmentsResult?>(
      future: _future,
      builder: (context, snapshot) {
        final result = snapshot.data;
        final segments = result?.forActivity(widget.activity.id) ?? const [];
        if (result == null || segments.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SectionCard(
            key: const ValueKey('segments-card'),
            icon: Icons.route_outlined,
            title: l10n.segCardTitle,
            child: Column(
              children: [
                for (final segment in segments)
                  () {
                    final effort = segment.effortOf(widget.activity.id)!;
                    final number = result.numberOf(segment);
                    final rank = segment.efforts.indexOf(effort) + 1;
                    final gap = segmentGapLabel(
                      l10n,
                      effort.seconds,
                      segment.efforts.first.seconds,
                    );
                    return ListTile(
                      key: ValueKey('activity-segment-$number'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${l10n.segName(number)} · '
                        '${segmentDistanceLabel(segment.length)}',
                      ),
                      subtitle: Text(
                        '${segmentTimeLabel(effort.seconds)} · '
                        '${l10n.segRank(rank, segment.efforts.length)} · '
                        '${rank == 1 ? l10n.segBest : gap ?? l10n.segBest}',
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SegmentDetailScreen(
                            segment: segment,
                            number: number,
                            activities: result.activities,
                            showTiles: widget.showTiles,
                          ),
                        ),
                      ),
                    );
                  }(),
              ],
            ),
          ),
        );
      },
    );
  }
}
