import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/models/local_activity.dart';
import '../../theme/design_tokens.dart';
import '../../util/dates.dart';
import '../activities/activity_icons.dart';
import 'calendar_data.dart';
import 'calendar_drag.dart';
import 'calendar_moves.dart';
import 'day_cell_parts.dart';
import 'day_section.dart';
import 'week_summary_card.dart';

/// Week and day in one: a strip of the seven days on top, below it the week's
/// days with their sessions. Tapping a day in the strip scrolls to it.
class WeekView extends StatefulWidget {
  const WeekView({
    super.key,
    required this.weekStart,
    required this.selectedDate,
    required this.data,
    required this.onSelect,
    required this.onDayActions,
    required this.today,
    this.clock,
    this.mover,
    this.onMove,
    this.onDrop,
    this.onWeekActions,
    this.loading = false,
    this.onRefresh,
  });

  final DateTime weekStart;
  final DateTime selectedDate;
  final CalendarData data;
  final ValueChanged<DateTime> onSelect;
  final ValueChanged<DateTime> onDayActions;
  final DateTime today;

  /// Test seam handed on to the day statistics.
  final DateTime Function()? clock;
  final CalendarMover? mover;
  final MoveRequest? onMove;
  final PlannedDrop? onDrop;
  final VoidCallback? onWeekActions;
  final bool loading;
  final Future<void> Function()? onRefresh;

  @override
  State<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  final _keys = List.generate(7, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _scrollToSelected(animate: false);
  }

  @override
  void didUpdateWidget(WeekView old) {
    super.didUpdateWidget(old);
    // Once loaded the days have their real height, so aim again.
    if (old.selectedDate != widget.selectedDate) {
      _scrollToSelected(animate: true);
    } else if (old.loading && !widget.loading) {
      _scrollToSelected(animate: false);
    }
  }

  DateTime _day(int i) => DateTime(
    widget.weekStart.year,
    widget.weekStart.month,
    widget.weekStart.day + i,
  );

  void _scrollToSelected({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (var i = 0; i < 7; i++) {
        final context = _keys[i].currentContext;
        if (_day(i) != widget.selectedDate || context == null) continue;
        final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        Scrollable.ensureVisible(
          context,
          duration: animate && !still
              ? const Duration(milliseconds: 240)
              : Duration.zero,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final week = PeriodSummary(
      data,
      widget.weekStart,
      _day(6),
      today: widget.today,
    );
    Widget list = SingleChildScrollView(
      key: const ValueKey('week-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        DesignSpace.s12,
        0,
        DesignSpace.s12,
        DesignSpace.s16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 7; i++)
            KeyedSubtree(
              key: _keys[i],
              child: DaySection(
                date: _day(i),
                data: data,
                today: widget.today,
                clock: widget.clock,
                selected: _day(i) == widget.selectedDate,
                onSelect: widget.onSelect,
                onDayActions: widget.onDayActions,
                mover: widget.mover,
                onMove: widget.onMove,
                onDrop: widget.onDrop,
                week: week,
              ),
            ),
          const SizedBox(height: DesignSpace.s16),
          WeekSummaryCard(summary: week, onWeekActions: widget.onWeekActions),
        ],
      ),
    );
    final refresh = widget.onRefresh;
    if (refresh != null) {
      list = RefreshIndicator(onRefresh: refresh, child: list);
    }
    return Column(
      children: [
        _strip(context),
        const Divider(height: 1),
        Expanded(child: list),
      ],
    );
  }

  Widget _strip(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: DesignSpace.s4),
    child: Row(
      key: const ValueKey('week-strip'),
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(child: _stripDay(context, _day(i))),
      ],
    ),
  );

  Widget _stripDay(BuildContext context, DateTime date) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final key = isoDate(date);
    final events = widget.data.eventsByDate[key] ?? const [];
    final activities =
        widget.data.activitiesByDate[key] ?? const <LocalActivity>[];
    final dayEvents = widget.data.dayEventsByDate[key] ?? const [];
    final selected = date == widget.selectedDate;
    final isToday = date == widget.today;
    final types = [
      for (final e in events)
        if (e.isTraining) e.type,
      for (final a in activities) a.type,
    ];
    final weekday = DateFormat.E(locale).format(date).replaceAll('.', '');
    return DayDropTarget(
      date: date,
      onDrop: widget.onDrop,
      builder: (context, hovering) => Semantics(
        button: true,
        selected: selected,
        label: daySemanticLabel(
          context,
          date,
          DaySummary.of(events, activities, dayEvents: dayEvents),
          dayEvents: dayEvents,
          today: widget.today,
        ),
        excludeSemantics: true,
        onTap: () => widget.onSelect(date),
        child: InkWell(
          key: ValueKey('strip-day-$key'),
          borderRadius: BorderRadius.circular(DesignRadius.panel),
          onTap: () => widget.onSelect(date),
          onLongPress: () => widget.onDayActions(date),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: DesignSpace.s4),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    weekday.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: DesignSpace.s4),
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: hovering != null
                        ? scheme.primary.withValues(alpha: 0.18)
                        : selected
                        ? scheme.primary
                        : null,
                    border: isToday && !selected
                        ? Border.all(color: scheme.primary)
                        : null,
                    borderRadius: BorderRadius.circular(DesignRadius.panel),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${date.day}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: selected
                            ? scheme.onPrimary
                            : isToday
                            ? scheme.primary
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignSpace.s4),
                SizedBox(
                  height: 6,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < types.length && i < 3; i++)
                        Container(
                          key: ValueKey('strip-dot-$key-$i'),
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: sportColor(types[i], scheme),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
