import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/models/local_event.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../../util/dates.dart';
import '../events/event_editor_screen.dart';
import '../events/event_labels.dart';
import '../today/readiness_card.dart' show readinessColor, readinessLevelLabel;
import 'calendar_data.dart';
import 'calendar_drag.dart';
import 'calendar_moves.dart';
import 'day_cell_parts.dart';
import 'day_events.dart';
import 'day_summary_card.dart';
import 'risk_badge.dart';
import 'session_card.dart';

/// Asks for a new day for a planned session.
typedef MoveRequest = void Function(LocalEvent event);

/// One day of the calendar list: its date and load, then a card per session.
/// Tapping the header opens the day's wellness values and statistics. A
/// planned session dragged onto it moves to this day.
class DaySection extends StatefulWidget {
  const DaySection({
    super.key,
    required this.date,
    required this.data,
    required this.today,
    required this.onDayActions,
    this.clock,
    this.selected = false,
    this.onSelect,
    this.mover,
    this.onMove,
    this.onDrop,
    this.week,
  });

  final DateTime date;
  final CalendarData data;
  final DateTime today;
  final DateTime Function()? clock;
  final bool selected;
  final ValueChanged<DateTime>? onSelect;
  final ValueChanged<DateTime> onDayActions;
  final CalendarMover? mover;
  final MoveRequest? onMove;
  final PlannedDrop? onDrop;

  /// The week the day is in, for the statistics card.
  final PeriodSummary? week;

  @override
  State<DaySection> createState() => _DaySectionState();
}

class _DaySectionState extends State<DaySection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final date = widget.date;
    final key = isoDate(date);
    final data = widget.data;
    final allEvents = data.eventsByDate[key] ?? const <LocalEvent>[];
    final events = allEvents
        .where((e) => e.isTraining && !isRaceCategory(e.category))
        .toList();
    final activities = data.activitiesByDate[key] ?? const [];
    final dayEvents = data.dayEventsByDate[key] ?? const <LocalEvent>[];
    final summary = DaySummary.of(allEvents, activities, dayEvents: dayEvents);
    final readiness = date.isAfter(widget.today)
        ? null
        : data.readinessByDate[key];
    final risk = data.riskByDate[key];
    final doneFamilies = {for (final a in activities) calendarSportOf(a.type)};

    return DayDropTarget(
      date: date,
      onDrop: widget.onDrop,
      builder: (context, hovering) {
        String? load;
        if (hovering != null) {
          load =
              '→ ${l10n.dayCardLoadDone(summary.plannedTss + (hovering.plannedLoad ?? 0))}';
        } else if (summary.plannedTss > 0) {
          load = l10n.dayCardLoadOfPlanned(summary.doneTss, summary.plannedTss);
        } else if (summary.doneTss > 0) {
          load = l10n.dayCardLoadDone(summary.doneTss);
        }
        return Container(
          key: ValueKey('day-section-$key'),
          margin: const EdgeInsets.only(bottom: DesignSpace.s24),
          decoration: BoxDecoration(
            color: hovering != null
                ? scheme.primary.withValues(alpha: 0.12)
                : null,
            borderRadius: BorderRadius.circular(DesignRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: InkWell(
                  key: ValueKey('day-header-$key'),
                  borderRadius: BorderRadius.circular(DesignRadius.panel),
                  onTap: () {
                    setState(() => _open = !_open);
                    widget.onSelect?.call(date);
                  },
                  onLongPress: () => widget.onDayActions(date),
                  child: Padding(
                    padding: const EdgeInsets.only(left: DesignSpace.s4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: DesignSpace.s8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                DateFormat.EEEE(locale).format(date),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                DateFormat.MMMMd(locale).format(date),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              Icon(
                                _open ? Icons.expand_less : Icons.expand_more,
                                size: 20,
                                color: scheme.onSurfaceVariant,
                              ),
                              if (date == widget.today)
                                Text(
                                  l10n.dayCardToday,
                                  key: const ValueKey('day-today-pill'),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              if (readiness != null)
                                ReadinessDot(level: readiness.level, size: 8),
                              if (risk != null) RiskBadge(info: risk, size: 16),
                              if (load != null)
                                Text(
                                  load,
                                  key: ValueKey(
                                    hovering != null
                                        ? 'drop-preview'
                                        : 'day-load-$key',
                                  ),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          key: ValueKey('day-actions-$key'),
                          tooltip: l10n.calDayActions,
                          onPressed: () => widget.onDayActions(date),
                          icon: const Icon(Icons.more_horiz),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (risk != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DesignSpace.s4,
                    0,
                    DesignSpace.s4,
                    DesignSpace.s8,
                  ),
                  child: Text(
                    riskLabel(l10n, risk),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              if (_open) ..._details(context, events: allEvents),
              for (final e in dayEvents)
                _DayEventRow(
                  event: e,
                  countdown: isRaceCategory(e.category)
                      ? raceCountdown(date, dayEvents, widget.today)
                      : null,
                ),
              for (final e in events)
                SessionCard.planned(
                  e,
                  covered: doneFamilies.contains(calendarSportOf(e.type)),
                  mover: widget.mover,
                  onMove: widget.onMove,
                ),
              for (final a in activities)
                SessionCard.done(a, showMap: widget.selected),
              if (events.isEmpty && activities.isEmpty && dayEvents.isEmpty)
                Padding(
                  key: ValueKey('day-empty-$key'),
                  padding: const EdgeInsets.fromLTRB(
                    DesignSpace.s4,
                    0,
                    DesignSpace.s4,
                    DesignSpace.s8,
                  ),
                  child: Text(
                    l10n.nothingPlannedOrLogged,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _details(
    BuildContext context, {
    required List<LocalEvent> events,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final date = widget.date;
    final key = isoDate(date);
    final data = widget.data;
    final wellness = data.wellnessByDate[key];
    final readiness = data.readinessByDate[key];
    final dayEvents = data.dayEventsByDate[key] ?? const <LocalEvent>[];
    final raw = wellness?.raw ?? const <String, dynamic>{};
    num? n(Object? v) => v is num && v > 0 ? v : null;
    final hrv = n(raw['hrv']);
    final rhr = n(raw['restingHR']);
    final sleep = n(raw['sleepSecs']);
    final fatigue = n(raw['fatigue']);
    final soreness = n(raw['soreness']);
    final pills = <Widget>[
      if (readiness != null && !date.isAfter(widget.today))
        _Pill(
          key: const ValueKey('day-readiness'),
          color: readinessColor(scheme, readiness.level),
          text: l10n.calReadiness(readinessLevelLabel(l10n, readiness.level)),
        ),
      if (hrv != null)
        _Pill(color: scheme.primary, text: l10n.calWellnessHrv(hrv.round())),
      if (rhr != null)
        _Pill(color: scheme.primary, text: l10n.calWellnessRhr(rhr.round())),
      if (sleep != null)
        _Pill(
          color: scheme.primary,
          text: l10n.calWellnessSleep((sleep / 3600).toStringAsFixed(1)),
        ),
      if (fatigue != null || soreness != null)
        _Pill(
          color: scheme.tertiary,
          text: l10n.calWellnessFeel(
            fatigue?.round().toString() ?? '–',
            soreness?.round().toString() ?? '–',
          ),
        ),
    ];
    return [
      if (pills.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: DesignSpace.s8),
          child: Wrap(
            spacing: DesignSpace.s8,
            runSpacing: DesignSpace.s8,
            children: pills,
          ),
        ),
      Padding(
        padding: const EdgeInsets.only(bottom: DesignSpace.s8),
        child: DaySummaryCard(
          events: events,
          activities: data.activitiesByDate[key] ?? const [],
          dayEvents: dayEvents,
          wellness: wellness,
          week: widget.week,
        ),
      ),
    ];
  }
}

class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: DesignSpace.s12,
      vertical: DesignSpace.s4,
    ),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(DesignRadius.pill),
    ),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(fontWeight: FontWeight.w500),
    ),
  );
}

/// A sick day, note, holiday, race … : its icon and colour, name, kind and
/// (for a multi-day entry) its span. Tap to edit it.
class _DayEventRow extends StatelessWidget {
  _DayEventRow({required this.event, this.countdown})
    : super(key: ValueKey('day-event-row-${event.id}'));

  final LocalEvent event;

  /// Days until a race, while it is ahead.
  final int? countdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final color = eventCategoryColor(event.category, theme.colorScheme);
    final end = DateTime.tryParse(event.raw['end_date_local'] as String? ?? '');
    final start = DateTime.tryParse(event.date);
    final span = end != null && start != null && end.isAfter(start)
        ? ' · ${DateFormat.MMMd(locale).format(start)}–${DateFormat.MMMd(locale).format(end)}'
        : '';
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EventEditorScreen(event: event)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          DesignSpace.s4,
          0,
          DesignSpace.s4,
          DesignSpace.s8,
        ),
        child: Row(
          children: [
            Icon(eventCategoryIcon(event.category), size: 20, color: color),
            const SizedBox(width: DesignSpace.s8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.name ?? eventCategoryLabel(l10n, event.category),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '${eventCategoryLabel(l10n, event.category)}$span'
                    '${(countdown ?? 0) > 0 ? ' · ${l10n.calRaceInDays(countdown!)}' : ''}',
                    style: theme.textTheme.labelSmall?.copyWith(color: color),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20),
          ],
        ),
      ),
    );
  }
}
