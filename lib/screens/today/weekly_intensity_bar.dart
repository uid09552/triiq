import 'package:material_ui/material_ui.dart';

import '../../data/models/local_activity.dart';
import '../../evaluation/intensity.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';

/// The 80/20 intensity distribution on Today: time easy / threshold / hard as
/// stacked bars (the colours of Statistics → Intensity distribution) with a
/// tick at the 80 % easy mark and the three shares underneath — for the last
/// four weeks (the figure 80/20 is judged on) and for this week so far.
/// Always visible: without enough zone time it says what is missing.
class WeeklyIntensityBar extends StatelessWidget {
  const WeeklyIntensityBar({
    super.key,
    required this.weekActivities,
    this.recentActivities = const [],
    this.minSeconds = 1800,
  });

  final List<LocalActivity> weekActivities;

  /// The last four weeks, this week included.
  final List<LocalActivity> recentActivities;
  final int minSeconds;

  /// More than this share above the first threshold is off the 80/20 mark
  /// (the session evaluator's limit for an easy session).
  static const hardShareLimit = 0.25;

  static ({int low, int moderate, int high}) _sum(List<LocalActivity> list) {
    var low = 0, moderate = 0, high = 0;
    for (final a in list) {
      final split = intensityOf(a.raw);
      if (split == null) continue;
      low += split.low;
      moderate += split.moderate;
      high += split.high;
    }
    return (low: low, moderate: moderate, high: high);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final week = _sum(weekActivities);
    final recent = _sum(
      recentActivities.isEmpty ? weekActivities : recentActivities,
    );
    int total(({int low, int moderate, int high}) s) =>
        s.low + s.moderate + s.high;
    final weekOk = total(week) >= minSeconds;
    final recentOk = recentActivities.isNotEmpty && total(recent) >= minSeconds;
    final judged = recentOk ? recent : (weekOk ? week : null);

    final header = Row(
      children: [
        Expanded(
          child: Text(
            l10n.weeklySplitTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        if (judged != null) ...[
          Builder(
            builder: (context) {
              final onTrack =
                  (judged.moderate + judged.high) / total(judged) <=
                  hardShareLimit;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    onTrack ? Icons.check_circle_outline : Icons.info_outline,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    onTrack
                        ? l10n.todayIntensityOnTrack
                        : l10n.todayIntensityOff,
                    key: const ValueKey('weekly-intensity-verdict'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ],
    );

    Widget row(String label, ({int low, int moderate, int high}) s, Key key) {
      final t = total(s);
      final shares = [s.low, s.moderate, s.high].map((v) => v / t).toList();
      final pct = [for (final v in shares) (v * 100).round()];
      final colors = [scheme.primary, scheme.tertiary, scheme.error];
      final summary = l10n.anIntensitySplit(pct[0], pct[1], pct[2]);
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Semantics(
          container: true,
          label: '$label: $summary',
          excludeSemantics: true,
          child: Column(
            key: key,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      summary,
                      key: ValueKey('${(key as ValueKey).value}-text'),
                      textAlign: TextAlign.end,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 10,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(DesignRadius.tag),
                      child: Row(
                        children: [
                          for (var i = 0; i < 3; i++)
                            if (shares[i] > 0)
                              Expanded(
                                flex: (shares[i] * 1000).round().clamp(1, 1000),
                                child: Container(color: colors[i]),
                              ),
                        ],
                      ),
                    ),
                    // The 80 % easy mark.
                    Align(
                      alignment: const Alignment(0.6, 0),
                      child: Container(width: 2, color: scheme.surface),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        key: const ValueKey('weekly-intensity'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (judged == null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.todayIntensityNoData,
                key: const ValueKey('weekly-intensity-empty'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            )
          else ...[
            if (recentOk)
              row(
                l10n.todayIntensityFourWeeks,
                recent,
                const ValueKey('weekly-intensity-4w'),
              ),
            if (weekOk)
              row(
                l10n.todayIntensityThisWeek,
                week,
                const ValueKey('weekly-intensity-week'),
              ),
          ],
        ],
      ),
    );
  }
}
