import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/progress_ring.dart';
import 'calendar_data.dart';
import 'day_cell_parts.dart';

/// The week's planned vs. done load and hours, and a ring per sport.
class WeekSummaryCard extends StatelessWidget {
  const WeekSummaryCard({super.key, required this.summary, this.onWeekActions});

  final PeriodSummary summary;
  final VoidCallback? onWeekActions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String hours(int minutes) => (minutes / 60).toStringAsFixed(1);
    final sports = [
      for (final s in CalendarSport.values)
        if ((summary.plannedMinutesBySport[s] ?? 0) > 0 ||
            (summary.doneMinutesBySport[s] ?? 0) > 0)
          s,
    ];
    return Card(
      key: const ValueKey('week-summary'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.calWeekPlanned(
                          summary.plannedTss,
                          hours(summary.plannedMinutes),
                        ),
                        style: theme.textTheme.bodySmall,
                      ),
                      Text(
                        l10n.calWeekDone(
                          summary.doneTss,
                          hours(summary.doneMinutes),
                        ),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onWeekActions != null)
                  IconButton(
                    key: const ValueKey('week-actions-button'),
                    tooltip: l10n.calWeekActions,
                    onPressed: onWeekActions,
                    icon: const Icon(Icons.more_horiz),
                  ),
              ],
            ),
            if (sports.isNotEmpty) ...[
              const SizedBox(height: 8),
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    for (final s in sports)
                      SizedBox(
                        width: 80,
                        child: ProgressRing(
                          size: 60,
                          strokeWidth: 5,
                          label: calendarSportLabel(l10n, s),
                          percentLabel:
                              (summary.plannedMinutesBySport[s] ?? 0) > 0
                              ? '${((summary.doneMinutesBySport[s] ?? 0) * 100 / summary.plannedMinutesBySport[s]!).round()}%'
                              : '–',
                          valueLabel:
                              '${hours(summary.doneMinutesBySport[s] ?? 0)} / '
                              '${hours(summary.plannedMinutesBySport[s] ?? 0)} h',
                          progress: (summary.plannedMinutesBySport[s] ?? 0) > 0
                              ? (summary.doneMinutesBySport[s] ?? 0) /
                                    summary.plannedMinutesBySport[s]!
                              : ((summary.doneMinutesBySport[s] ?? 0) > 0
                                    ? 1
                                    : 0),
                          color: calendarSportColor(s, scheme),
                          doneColor: calendarSportColor(s, scheme),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
