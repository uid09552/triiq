import 'package:material_ui/material_ui.dart';

import '../../data/models/local_activity.dart';
import '../../data/repositories/activities_repository.dart';
import '../../evaluation/session_highlights.dart';
import '../../l10n/app_localizations.dart';
import '../../util/dates.dart';
import '../../widgets/section_card.dart';

/// Loads the sessions of the 90 days up to [newest] for the comparison.
typedef HighlightsHistory =
    Future<List<LocalActivity>> Function(String oldest, String newest);

/// "Compared with your usual": the session against the athlete's own recent
/// history — efficiency against similar sessions, rest before it, its share
/// of the week's load and its rank. Cache only; hides itself while loading
/// or when there is nothing to say.
class SessionHighlightsCard extends StatefulWidget {
  SessionHighlightsCard({
    super.key,
    required this.activity,
    HighlightsHistory? history,
  }) : history = history ?? ActivitiesRepository().getRange;

  final LocalActivity activity;
  final HighlightsHistory history;

  @override
  State<SessionHighlightsCard> createState() => _SessionHighlightsCardState();
}

class _SessionHighlightsCardState extends State<SessionHighlightsCard> {
  SessionHighlights? _highlights;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final day = DateTime.tryParse(widget.activity.date);
    if (day == null) return;
    try {
      final rows = await widget.history(
        isoDate(day.subtract(const Duration(days: 90))),
        isoDate(day.add(const Duration(days: 7))),
      );
      if (!mounted) return;
      setState(() => _highlights = computeHighlights(widget.activity, rows));
    } catch (error) {
      debugPrint('Highlights: cannot read the cache: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final h = _highlights;
    if (h == null || h.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;

    final rows = <Widget>[];
    final eff = h.efficiency;
    final delta = h.efficiencyDeltaPercent;
    if (eff != null) {
      if (delta == null) {
        rows.add(
          _Row(
            key: const ValueKey('hl-efficiency'),
            icon: Icons.speed_outlined,
            big: eff.toStringAsFixed(2),
            text: l10n.hlEfficiencyNew(
              eff.toStringAsFixed(2),
              h.efficiencyIsPower ? l10n.hlUnitPower : l10n.hlUnitSpeed,
            ),
          ),
        );
      } else {
        final pct = delta.abs().round();
        final flat = pct < 2;
        rows.add(
          _Row(
            key: const ValueKey('hl-efficiency'),
            icon: flat
                ? Icons.trending_flat
                : delta > 0
                ? Icons.trending_up
                : Icons.trending_down,
            big: flat ? '≈' : '${delta > 0 ? '+' : '−'}$pct %',
            text: flat
                ? l10n.hlEfficiencyFlat(h.efficiencySamples)
                : delta > 0
                ? l10n.hlEfficiencyUp('$pct', h.efficiencySamples)
                : l10n.hlEfficiencyDown('$pct', h.efficiencySamples),
          ),
        );
      }
    }
    final share = h.weekSharePercent;
    if (share != null) {
      rows.add(
        _Row(
          key: const ValueKey('hl-week'),
          icon: Icons.date_range_outlined,
          big: '$share %',
          text: l10n.hlWeekShare(h.weekLoad ?? 0),
        ),
      );
    }
    final rest = h.restDays;
    if (rest != null) {
      rows.add(
        _Row(
          key: const ValueKey('hl-rest'),
          icon: Icons.bedtime_outlined,
          big: '$rest d',
          text: l10n.hlRest(rest),
        ),
      );
    }
    final longest = h.longestRank;
    if (longest != null && longest <= 3) {
      rows.add(
        _Row(
          key: const ValueKey('hl-longest'),
          icon: Icons.timer_outlined,
          big: '#$longest',
          text: l10n.hlRankLongest(longest, h.rankPool),
        ),
      );
    }
    final loadRank = h.loadRank;
    if (loadRank != null && loadRank <= 3) {
      rows.add(
        _Row(
          key: const ValueKey('hl-load'),
          icon: Icons.bolt_outlined,
          big: '#$loadRank',
          text: l10n.hlRankLoad(loadRank, h.rankPool),
        ),
      );
    }
    if (rows.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SectionCard(
        icon: Icons.insights_outlined,
        title: l10n.hlTitle,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) const Divider(height: 20),
              rows[i],
            ],
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.big,
    required this.text,
  });

  final IconData icon;
  final String big;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      label: '$big. $text',
      excludeSemantics: true,
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          SizedBox(
            width: 72,
            child: Text(
              big,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
