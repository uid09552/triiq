import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../../util/dates.dart';
import 'calendar_data.dart';
import 'calendar_level.dart';

/// What the title dropdown was used for: another view or period, or a fresh
/// sync.
typedef ViewChoice = ({CalendarLevel level, DateTime date, bool refresh});

/// The dropdown under the calendar's title: switch between week, month and
/// year, or jump to a week, month or year. Weeks show their training hours
/// (done, else planned) from the cache.
Future<ViewChoice?> showViewPicker(
  BuildContext context, {
  required CalendarLevel level,
  required DateTime date,
  required DateTime today,
  required CalendarLoader loader,
}) => showDialog<ViewChoice>(
  context: context,
  builder: (_) =>
      _ViewPicker(level: level, date: date, today: today, loader: loader),
);

class _ViewPicker extends StatefulWidget {
  const _ViewPicker({
    required this.level,
    required this.date,
    required this.today,
    required this.loader,
  });

  final CalendarLevel level;
  final DateTime date;
  final DateTime today;
  final CalendarLoader loader;

  @override
  State<_ViewPicker> createState() => _ViewPickerState();
}

class _ViewPickerState extends State<_ViewPicker> {
  late DateTime _shown = DateTime(widget.date.year, widget.date.month);
  CalendarData _data = const CalendarData();

  @override
  void initState() {
    super.initState();
    _read();
  }

  Future<void> _read() async {
    if (widget.level != CalendarLevel.week) return;
    final month = _shown;
    final (from, to) = calendarRange(CalendarLevel.month, month);
    try {
      final data = await widget.loader.read(from, to);
      if (mounted && month == _shown) setState(() => _data = data);
    } catch (error) {
      debugPrint('ViewPicker: cannot read: $error');
    }
  }

  void _pick(CalendarLevel level, DateTime date, {bool refresh = false}) =>
      Navigator.of(context).pop((level: level, date: date, refresh: refresh));

  void _page(int amount) {
    setState(() {
      _shown = widget.level == CalendarLevel.week
          ? DateTime(_shown.year, _shown.month + amount)
          : DateTime(_shown.year + amount, _shown.month);
      _data = const CalendarData();
    });
    _read();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Dialog(
      key: const ValueKey('view-picker'),
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.fromLTRB(
        DesignSpace.s12,
        64,
        DesignSpace.s12,
        DesignSpace.s16,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignRadius.panel),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(DesignSpace.s8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.center,
                spacing: DesignSpace.s8,
                children: [
                  for (final (value, label) in [
                    (CalendarLevel.week, l10n.calendarWeek),
                    (CalendarLevel.month, l10n.calendarMonth),
                    (CalendarLevel.year, l10n.calendarYear),
                  ])
                    ChoiceChip(
                      key: ValueKey('level-${value.name}'),
                      label: Text(label),
                      selected: widget.level == value,
                      onSelected: (_) => _pick(value, widget.date),
                    ),
                ],
              ),
              if (widget.level != CalendarLevel.year)
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('picker-prev'),
                      tooltip: l10n.calPrevious,
                      onPressed: () => _page(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        widget.level == CalendarLevel.week
                            ? DateFormat.yMMMM(locale).format(_shown)
                            : '${_shown.year}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('picker-next'),
                      tooltip: l10n.calNext,
                      onPressed: () => _page(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ..._choices(context, l10n, locale),
              const Divider(),
              TextButton.icon(
                key: const ValueKey('calendar-refresh'),
                onPressed: () =>
                    _pick(widget.level, widget.date, refresh: true),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.refreshTooltip),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _choices(
    BuildContext context,
    AppLocalizations l10n,
    String locale,
  ) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(DesignRadius.control),
    );
    switch (widget.level) {
      case CalendarLevel.week:
        final last = DateTime(_shown.year, _shown.month + 1, 0);
        return [
          for (
            var monday = startOfWeek(_shown);
            !monday.isAfter(last);
            monday = DateTime(monday.year, monday.month, monday.day + 7)
          )
            _weekRow(context, l10n, locale, monday, shape),
        ];
      case CalendarLevel.month:
        return [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: DesignSpace.s8,
            children: [
              for (var m = 1; m <= 12; m++)
                ChoiceChip(
                  key: ValueKey('picker-month-$m'),
                  label: Text(
                    DateFormat.MMM(locale).format(DateTime(_shown.year, m)),
                  ),
                  selected:
                      widget.date.year == _shown.year && widget.date.month == m,
                  onSelected: (_) {
                    final days = DateTime(_shown.year, m + 1, 0).day;
                    final day = widget.date.day > days ? days : widget.date.day;
                    _pick(CalendarLevel.month, DateTime(_shown.year, m, day));
                  },
                ),
            ],
          ),
        ];
      case CalendarLevel.year:
        return [
          for (var y = widget.today.year - 3; y <= widget.today.year + 1; y++)
            ListTile(
              key: ValueKey('picker-year-$y'),
              shape: shape,
              selected: y == widget.date.year,
              title: Text('$y'),
              onTap: () => _pick(
                CalendarLevel.year,
                shiftPeriod(
                  CalendarLevel.year,
                  widget.date,
                  y - widget.date.year,
                ),
              ),
            ),
        ];
    }
  }

  Widget _weekRow(
    BuildContext context,
    AppLocalizations l10n,
    String locale,
    DateTime monday,
    ShapeBorder shape,
  ) {
    final sunday = DateTime(monday.year, monday.month, monday.day + 6);
    final summary = PeriodSummary(_data, monday, sunday, today: widget.today);
    final minutes = summary.doneMinutes > 0
        ? summary.doneMinutes
        : summary.plannedMinutes;
    final selected = startOfWeek(widget.date) == monday;
    return ListTile(
      key: ValueKey('picker-week-${isoDate(monday)}'),
      dense: true,
      shape: shape,
      selected: selected,
      title: Text(
        '${l10n.calBreadcrumbWeek(isoWeekNumber(monday))} · '
        '${DateFormat.MMMd(locale).format(monday)} – '
        '${DateFormat.MMMd(locale).format(sunday)}',
      ),
      trailing: minutes > 0
          ? Text('${(minutes / 60).toStringAsFixed(1)} h')
          : null,
      // The same weekday as now, in the week picked.
      onTap: () => _pick(
        CalendarLevel.week,
        DateTime(
          monday.year,
          monday.month,
          monday.day + widget.date.weekday - 1,
        ),
      ),
    );
  }
}
