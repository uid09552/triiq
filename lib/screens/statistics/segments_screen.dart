import 'package:material_ui/material_ui.dart';

import '../../evaluation/activity_route.dart';
import '../../evaluation/segment_service.dart';
import '../../evaluation/segments.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/charts/stream_chart.dart' show clockLabel;
import '../../widgets/status_message.dart';
import '../activities/activity_icons.dart' show formatIsoDate;
import '../activities/route_card.dart';
import 'segment_detail_screen.dart';

/// "1.0 km".
String segmentDistanceLabel(double metres) =>
    '${(metres / 1000).toStringAsFixed(1)} km';

/// The elapsed time of a pass, and of a gap behind the best.
String segmentTimeLabel(double seconds) => clockLabel(seconds.round());

/// "+0:12 behind best", or null when the pass is as fast as the best.
String? segmentGapLabel(AppLocalizations l10n, double seconds, double best) {
  final gap = (seconds - best).round();
  return gap <= 0 ? null : l10n.segBehindBest('+${clockLabel(gap)}');
}

/// A date that doesn't break in the middle when it wraps.
String segmentDateLabel(String isoDate) =>
    formatIsoDate(isoDate).replaceAll(' ', '\u00a0');

/// The stretches the latest runs and rides repeat, found on this device.
class SegmentsScreen extends StatefulWidget {
  SegmentsScreen({super.key, SegmentService? service, this.showTiles = true})
    : service = service ?? SegmentService();

  final SegmentService service;

  /// Test seam: draw the maps without fetching tiles.
  final bool showTiles;

  @override
  State<SegmentsScreen> createState() => _SegmentsScreenState();
}

class _SegmentsScreenState extends State<SegmentsScreen> {
  SegmentsResult? _result;
  SegmentSport _sport = SegmentSport.ride;
  Object? _error;
  bool _loading = true;
  int _done = 0, _total = 0;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final generation = ++_generation;
    bool stale() => !mounted || generation != _generation;
    setState(() {
      _loading = true;
      _error = null;
      _done = 0;
      _total = 0;
    });
    try {
      final result = await widget.service.load(
        cancelled: stale,
        onProgress: (done, total) {
          if (stale()) return;
          setState(() {
            _done = done;
            _total = total;
          });
        },
      );
      if (stale()) return;
      setState(() {
        if (_result == null &&
            result.of(SegmentSport.ride).isEmpty &&
            result.of(SegmentSport.run).isNotEmpty) {
          _sport = SegmentSport.run;
        }
        _result = result;
        _loading = false;
      });
    } catch (e) {
      if (stale()) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.segTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: _body(context, l10n),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final result = _result;
    final segments = result?.of(_sport) ?? const <FrequentSegment>[];
    final hasPool = result != null && result.candidates > 0;
    final header = <Widget>[
      if (_loading) ...[
        LinearProgressIndicator(
          value: _total == 0 || _done >= _total ? null : _done / _total,
        ),
        const SizedBox(height: 8),
        Text(
          _done < _total ? l10n.segReading(_done, _total) : l10n.segFinding,
          style: muted,
        ),
        const SizedBox(height: 12),
      ],
      if (_error != null) StatusMessage.error(error: _error!, onRetry: _load),
      if (result != null && !hasPool)
        StatusMessage.needsSync(
          context,
          title: l10n.segNoneTitle,
          reason: l10n.segNoneReason,
          icon: Icons.route_outlined,
        ),
      if (hasPool) ...[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SegmentedButton<SegmentSport>(
            key: const ValueKey('segments-sport'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: SegmentSport.ride,
                label: Text(l10n.anSportRide),
              ),
              ButtonSegment(
                value: SegmentSport.run,
                label: Text(l10n.anSportRun),
              ),
            ],
            selected: {_sport},
            onSelectionChanged: (s) => setState(() => _sport = s.first),
          ),
        ),
        const SizedBox(height: 12),
        if (result.missing > 0 && !_loading)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(l10n.segMissing(result.missing), style: muted),
              TextButton(
                key: const ValueKey('segments-retry'),
                // No side padding: a wrapped button lines up with the text.
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  alignment: AlignmentDirectional.centerStart,
                ),
                onPressed: _load,
                child: Text(l10n.retryButton),
              ),
            ],
          ),
        if (segments.isEmpty && !_loading)
          StatusMessage(
            title: l10n.segNoneTitle,
            reason: l10n.segNoneReason,
            icon: Icons.route_outlined,
          ),
      ],
    ];
    final footer = hasPool;
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 1 + segments.length + (footer ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: header,
          );
        }
        if (i > segments.length) return Text(l10n.segHint, style: muted);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _SegmentCard(
            key: ValueKey('segment-$i'),
            number: i,
            segment: segments[i - 1],
            result: result!,
            showTiles: widget.showTiles,
          ),
        );
      },
    );
  }
}

class _SegmentCard extends StatelessWidget {
  const _SegmentCard({
    super.key,
    required this.number,
    required this.segment,
    required this.result,
    required this.showTiles,
  });

  final int number;
  final FrequentSegment segment;
  final SegmentsResult result;
  final bool showTiles;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    String date(SegmentEffort e) =>
        segmentDateLabel(result.activities[e.activityId]?.date ?? '');
    final best = segment.efforts.first;
    var latest = best;
    for (final e in segment.efforts) {
      final a = result.activities[e.activityId]?.date ?? '';
      final b = result.activities[latest.activityId]?.date ?? '';
      if (a.compareTo(b) > 0) latest = e;
    }
    final gap = segmentGapLabel(l10n, latest.seconds, best.seconds);
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SegmentDetailScreen(
              segment: segment,
              number: number,
              activities: result.activities,
              showTiles: showTiles,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 120,
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: RouteMap(
                    route: ActivityRoute(segment.points),
                    showTiles: showTiles,
                    padding: 16,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.segName(number),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${segmentDistanceLabel(segment.length)} · '
                    '${l10n.segEfforts(segment.efforts.length)}',
                    style: muted,
                  ),
                  const SizedBox(height: 8),
                  Text('${l10n.segBest}: ${segmentTimeLabel(best.seconds)}'),
                  Text(date(best), style: muted),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.segLatest}: ${segmentTimeLabel(latest.seconds)}'
                    '${gap == null ? '' : ' ($gap)'}',
                  ),
                  Text(date(latest), style: muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
