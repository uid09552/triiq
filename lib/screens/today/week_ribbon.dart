import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/models/local_activity.dart';
import '../../data/models/local_event.dart';
import '../../evaluation/readiness.dart';
import '../../l10n/app_localizations.dart';
import '../../util/dates.dart';
import '../../widgets/day_peek.dart';
import '../../widgets/main_navigation.dart';
import '../../widgets/peekable.dart';
import '../activities/activity_icons.dart' show sportColor;
import '../calendar/calendar_day_marker.dart';

enum RibbonDay { done, planned, missed, rest }

/// What a day of the week looks like on the ribbon: something done, still
/// planned (today or later), planned but not done (earlier), or rest.
RibbonDay ribbonDayStatus(
  DateTime day,
  DateTime today,
  List<LocalActivity> activities,
  List<LocalEvent> events,
) {
  final iso = isoDate(day);
  if (activities.any((a) => a.date == iso)) return RibbonDay.done;
  if (events.any((e) => e.date == iso && e.isTraining)) {
    return dateOnly(day).isBefore(dateOnly(today))
        ? RibbonDay.missed
        : RibbonDay.planned;
  }
  return RibbonDay.rest;
}

/// Mon–Sun as seven dots under the hero: done, planned, missed or rest,
/// today ringed. A tap opens that day in the Calendar; press and hold
/// peeks at the day ([DayPeek]) from the week Today already holds, with
/// the day's readiness read from the cache alongside.
class WeekRibbon extends StatelessWidget {
  const WeekRibbon({
    super.key,
    required this.today,
    required this.activities,
    required this.events,
    this.readinessFor,
  });

  final DateTime today;
  final List<LocalActivity> activities;
  final List<LocalEvent> events;

  /// Reads a day's readiness for its peek; the cache by default.
  final Future<Readiness?> Function(DateTime day)? readinessFor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final monday = startOfWeek(today);

    return Card(
      key: const ValueKey('week-ribbon'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: _DayDot(
                  day: DateTime(monday.year, monday.month, monday.day + i),
                  status: ribbonDayStatus(
                    DateTime(monday.year, monday.month, monday.day + i),
                    today,
                    activities,
                    events,
                  ),
                  isToday:
                      isoDate(
                        DateTime(monday.year, monday.month, monday.day + i),
                      ) ==
                      isoDate(today),
                  peek: DayPeekData(
                    day: DateTime(monday.year, monday.month, monday.day + i),
                    planned: [
                      for (final e in events)
                        if (e.isTraining &&
                            e.date ==
                                isoDate(
                                  DateTime(
                                    monday.year,
                                    monday.month,
                                    monday.day + i,
                                  ),
                                ))
                          e,
                    ],
                    activities: [
                      for (final a in activities)
                        if (a.date ==
                            isoDate(
                              DateTime(
                                monday.year,
                                monday.month,
                                monday.day + i,
                              ),
                            ))
                          a,
                    ],
                  ),
                  readinessFor: readinessFor,
                  locale: locale,
                  l10n: l10n,
                  scheme: scheme,
                  theme: theme,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  const _DayDot({
    required this.day,
    required this.status,
    required this.isToday,
    required this.peek,
    required this.readinessFor,
    required this.locale,
    required this.l10n,
    required this.scheme,
    required this.theme,
  });

  final DateTime day;
  final RibbonDay status;
  final bool isToday;
  final DayPeekData peek;
  final Future<Readiness?> Function(DateTime day)? readinessFor;
  final String locale;
  final AppLocalizations l10n;
  final ColorScheme scheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      RibbonDay.done => l10n.ribbonDone,
      RibbonDay.planned => l10n.ribbonPlanned,
      RibbonDay.missed => l10n.ribbonMissed,
      RibbonDay.rest => l10n.ribbonRest,
    };
    // Streak style: a day with a session is a filled circle with that
    // sport's icon; any other day is an outlined circle with its date.
    // Shape as well as colour: filled + icon (done), primary ring (planned),
    // red ring (missed), faint ring (rest).
    const size = 34.0;
    final done = peek.activities.isNotEmpty ? peek.activities.first : null;
    final ringColor = switch (status) {
      RibbonDay.done => scheme.primary,
      RibbonDay.planned => scheme.primary,
      RibbonDay.missed => scheme.error,
      RibbonDay.rest => scheme.outlineVariant,
    };
    final numberColor = switch (status) {
      RibbonDay.done => scheme.primary,
      RibbonDay.planned => scheme.primary,
      RibbonDay.missed => scheme.error,
      RibbonDay.rest => scheme.onSurfaceVariant,
    };
    final Widget dot = status == RibbonDay.done
        ? CalendarDayMarker(
            type: done?.type,
            color: sportColor(done?.type, scheme),
            size: size,
          )
        : Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ringColor, width: isToday ? 2.5 : 1.5),
            ),
            child: Text(
              '${day.day}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: numberColor,
                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          );
    final weekday = DateFormat.E(locale).format(day);
    final loadReadiness = readinessFor ?? DayPeekSource().readiness;
    return Peekable(
      width: 320,
      estimatedHeight: 260,
      preview: (_) =>
          DayPeek(data: peek, readinessLoader: () => loadReadiness(day)),
      child: Semantics(
        button: true,
        selected: isToday,
        label: l10n.ribbonDaySemantics(
          DateFormat.MMMEd(locale).format(day),
          label,
        ),
        excludeSemantics: true,
        child: InkWell(
          key: ValueKey('ribbon-${isoDate(day)}'),
          borderRadius: BorderRadius.circular(8),
          onTap: () => MainNavigation.instance.openCalendar(day),
          child: Container(
            constraints: const BoxConstraints(minHeight: 64),
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: isToday
                ? BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  )
                : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  weekday,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: isToday
                        ? scheme.onPrimaryContainer
                        : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                dot,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
