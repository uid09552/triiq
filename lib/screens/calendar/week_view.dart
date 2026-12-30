import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:intl/intl.dart';

import '../../data/models/local_activity.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../../util/dates.dart';
import '../activities/activity_icons.dart';
import 'calendar_data.dart';
import 'calendar_drag.dart';
import 'calendar_level.dart';
import 'calendar_moves.dart';
import 'day_cell_parts.dart';
import 'day_section.dart';
import 'week_brake_physics.dart';
import 'week_summary_card.dart';

/// Week and day in one: a strip of the shown week's days on top, below it an
/// endless list of days, newest first. Scrolling down goes back in time, week
/// after week; the strip and the date follow the day at the top.
class WeekView extends StatefulWidget {
  const WeekView({
    super.key,
    required this.selectedDate,
    required this.data,
    required this.onSelect,
    required this.onVisibleDay,
    required this.onDayActions,
    required this.today,
    required this.onWeekActions,
    this.clock,
    this.mover,
    this.onMove,
    this.onDrop,
    this.loading = false,
  });

  final DateTime selectedDate;
  final CalendarData data;
  final ValueChanged<DateTime> onSelect;

  /// Scrolling brought another day to the top.
  final ValueChanged<DateTime> onVisibleDay;
  final ValueChanged<DateTime> onDayActions;
  final DateTime today;

  /// The actions of the week starting on the given Monday.
  final ValueChanged<DateTime> onWeekActions;

  /// Test seam handed on to the day statistics.
  final DateTime Function()? clock;
  final CalendarMover? mover;
  final MoveRequest? onMove;
  final PlannedDrop? onDrop;
  final bool loading;

  @override
  State<WeekView> createState() => _WeekViewState();
}

class _WeekViewState extends State<WeekView> {
  /// The week the list is laid out around: newer ones grow upwards from it,
  /// older ones downwards.
  late DateTime _anchor = startOfWeek(widget.selectedDate);

  /// The date last asked for from outside (not by scrolling); its sessions
  /// show their route maps.
  late DateTime _chosen = widget.selectedDate;

  ScrollController _controller = ScrollController();
  final _days = <DateTime, GlobalKey>{};
  final _weeks = <DateTime, GlobalKey>{};
  DateTime? _reported;
  bool _aiming = false;
  bool _scrolled = false;

  /// Bumped to start the list afresh, at the top of the new anchor week.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scrollTo(_chosen, animate: false);
  }

  @override
  void didUpdateWidget(WeekView old) {
    super.didUpdateWidget(old);
    final date = widget.selectedDate;
    if (date != old.selectedDate && date != _reported) {
      _chosen = date;
      _reported = null;
      _scrolled = false;
      if (_days[date]?.currentContext == null) {
        // Not laid out: start the list afresh around that week.
        _anchor = startOfWeek(date);
        _generation++;
        _days.clear();
        _weeks.clear();
        final previous = _controller;
        WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
        _controller = ScrollController();
        _scrollTo(date, animate: false);
      } else {
        _scrollTo(date, animate: true);
      }
    } else if (old.loading && !widget.loading && !_scrolled) {
      // Once loaded the days have their real height, so aim again.
      _scrollTo(_chosen, animate: false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static DateTime _plus(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  void _scrollTo(DateTime date, {required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final target = _days[date]?.currentContext;
      if (target == null) return;
      final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      _aiming = true;
      await Scrollable.ensureVisible(
        target,
        duration: animate && !still
            ? const Duration(milliseconds: 240)
            : Duration.zero,
        curve: Curves.easeOutCubic,
      );
      _aiming = false;
    });
  }

  /// The scroll offset at which [key]'s box reaches the top.
  double? _offsetOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    if (box == null || !box.attached) return null;
    return RenderAbstractViewport.maybeOf(box)
        ?.getOffsetToReveal(box, 0)
        .offset;
  }

  Iterable<double> _boundaries() => _weeks.values.map(_offsetOf).nonNulls;

  bool _onScroll(ScrollUpdateNotification notification) {
    if (notification.depth != 0 || _aiming) return false;
    _scrolled = true;
    final top = notification.metrics.pixels + DesignSpace.s48;
    DateTime? day;
    var best = double.negativeInfinity;
    for (final MapEntry(key: date, value: key) in _days.entries) {
      final offset = _offsetOf(key);
      if (offset != null && offset <= top && offset > best) {
        best = offset;
        day = date;
      }
    }
    if (day != null && day != widget.selectedDate) {
      _reported = day;
      widget.onVisibleDay(day);
    }
    return false;
  }

  Widget _week(BuildContext context, DateTime monday) {
    final data = widget.data;
    final summary = PeriodSummary(
      data,
      monday,
      _plus(monday, 6),
      today: widget.today,
    );
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    return Padding(
      key: _weeks.putIfAbsent(monday, GlobalKey.new),
      padding: const EdgeInsets.symmetric(horizontal: DesignSpace.s8),
      child: Column(
        key: ValueKey('week-block-${isoDate(monday)}'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignSpace.s4,
              DesignSpace.s12,
              0,
              DesignSpace.s8,
            ),
            child: Text(
              '${l10n.calBreadcrumbWeek(isoWeekNumber(monday))} · '
              '${DateFormat.MMMd(locale).format(monday)} – '
              '${DateFormat.MMMd(locale).format(_plus(monday, 6))}',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          WeekSummaryCard(
            summary: summary,
            onWeekActions: () => widget.onWeekActions(monday),
          ),
          const SizedBox(height: DesignSpace.s16),
          for (var i = 6; i >= 0; i--)
            KeyedSubtree(
              key: _days.putIfAbsent(_plus(monday, i), GlobalKey.new),
              child: DaySection(
                date: _plus(monday, i),
                data: data,
                today: widget.today,
                clock: widget.clock,
                selected: _plus(monday, i) == _chosen,
                onSelect: widget.onSelect,
                onDayActions: widget.onDayActions,
                mover: widget.mover,
                onMove: widget.onMove,
                onDrop: widget.onDrop,
                week: summary,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const center = ValueKey('week-list-center');
    final list = NotificationListener<ScrollUpdateNotification>(
      onNotification: _onScroll,
      child: CustomScrollView(
        key: ValueKey('week-list-$_generation'),
        controller: _controller,
        center: center,
        physics: WeekBrakePhysics(
          boundaries: _boundaries,
          parent: const AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // Newer weeks, growing upwards.
          SliverList.builder(
            itemBuilder: (context, i) =>
                _week(context, _plus(_anchor, 7 * (i + 1))),
          ),
          // The anchor week and the older ones.
          SliverList.builder(
            key: center,
            itemBuilder: (context, i) => _week(context, _plus(_anchor, -7 * i)),
          ),
        ],
      ),
    );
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
          Expanded(
            child: _stripDay(
              context,
              _plus(startOfWeek(widget.selectedDate), i),
            ),
          ),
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
