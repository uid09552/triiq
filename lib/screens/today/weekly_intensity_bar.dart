import 'package:flutter/material.dart';

import '../../data/models/local_activity.dart';
import '../../evaluation/intensity.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';

/// This week's intensity distribution on Today: time easy / threshold / hard
/// as one stacked bar (the colours of Statistics → Intensity distribution)
/// with a tick at the 80 % easy mark, and the three shares underneath.
/// Renders nothing until the week has at least [minSeconds] of zone time.
class WeeklyIntensityBar extends StatelessWidget {
  const WeeklyIntensityBar({
    super.key,
    required this.weekActivities,
    this.minSeconds = 1800,
  });

  final List<LocalActivity> weekActivities;
  final int minSeconds;

  /// More than this share above the first threshold is off the 80/20 mark
  /// (the session evaluator's limit for an easy session).
  static const hardShareLimit = 0.25;

  @override
  Widget build(BuildContext context) {
    var low = 0, moderate = 0, high = 0;
    for (final a in weekActivities) {
      final split = intensityOf(a.raw);
      if (split == null) continue;
      low += split.low;
      moderate += split.moderate;
      high += split.high;
    }
    final total = low + moderate + high;
    if (total < minSeconds) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = [scheme.primary, scheme.tertiary, scheme.error];
    final shares = [low, moderate, high].map((s) => s / total).toList();
    final pct = [for (final s in shares) (s * 100).round()];
    final onTrack = (moderate + high) / total <= hardShareLimit;
    final summary = l10n.anIntensitySplit(pct[0], pct[1], pct[2]);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Semantics(
        container: true,
        label: '${l10n.weeklySplitTitle}: $summary',
        excludeSemantics: true,
        child: Column(
          key: const ValueKey('weekly-intensity'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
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
                Icon(
                  onTrack ? Icons.check_circle_outline : Icons.info_outline,
                  size: 14,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  onTrack ? l10n.todayIntensityOnTrack : l10n.todayIntensityOff,
                  key: const ValueKey('weekly-intensity-verdict'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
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
            const SizedBox(height: 4),
            Text(
              summary,
              key: const ValueKey('weekly-intensity-text'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
