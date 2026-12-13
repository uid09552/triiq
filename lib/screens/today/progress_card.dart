import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/models/local_activity.dart';
import '../../data/repositories/activities_repository.dart';
import '../../evaluation/session_evaluator.dart' show sportFamily;
import '../../l10n/app_localizations.dart';
import '../../util/clock.dart';
import '../../util/dates.dart';
import '../../widgets/section_card.dart';
import '../activities/activity_icons.dart';
import '../../diagnostics/error_log.dart';

/// One calendar week (Monday start) of training, for the progress chart.
class WeekProgress {
  const WeekProgress({
    required this.start,
    required this.meters,
    required this.elevation,
    required this.seconds,
  });

  final DateTime start;
  final double meters;
  final double elevation;
  final int seconds;

  DateTime get end => DateTime(start.year, start.month, start.day + 6);
}

/// Which sports the progress card sums: everything, or one family.
enum ProgressSport {
  all,
  ride,
  run,
  swim;

  bool matches(String? type) => this == all || sportFamily(type) == name;
}

/// The last [weeks] weeks up to and including the one containing [today],
/// oldest first, summing the activities of [sport].
List<WeekProgress> weeklyProgress(
  List<LocalActivity> activities,
  DateTime today, {
  int weeks = 12,
  ProgressSport sport = ProgressSport.all,
}) {
  final monday = startOfWeek(today);
  final result = <WeekProgress>[];
  for (var i = weeks - 1; i >= 0; i--) {
    final start = DateTime(monday.year, monday.month, monday.day - 7 * i);
    final first = isoDate(start);
    final last = isoDate(DateTime(start.year, start.month, start.day + 6));
    var meters = 0.0;
    var elevation = 0.0;
    var seconds = 0;
    for (final a in activities) {
      if (a.date.compareTo(first) < 0 || a.date.compareTo(last) > 0) continue;
      if (!sport.matches(a.type)) continue;
      meters += a.distance ?? 0;
      final gain = a.raw['total_elevation_gain'];
      if (gain is num) elevation += gain.toDouble();
      seconds += a.movingTime ?? 0;
    }
    result.add(
      WeekProgress(
        start: start,
        meters: meters,
        elevation: elevation,
        seconds: seconds,
      ),
    );
  }
  return result;
}

/// "Progress": the selected week's distance, elevation and
/// time over a 12-week line, with a sport filter. Tap or drag the chart to
/// pick a week. Reads the local cache only.
class ProgressCard extends StatefulWidget {
  const ProgressCard({
    super.key,
    this.repository,
    this.initialSport = ProgressSport.all,
    this.weeks = 12,
  });

  final ActivitiesRepository? repository;
  final ProgressSport initialSport;
  final int weeks;

  @override
  State<ProgressCard> createState() => _ProgressCardState();
}

class _ProgressCardState extends State<ProgressCard> {
  late ProgressSport _sport = widget.initialSport;
  List<LocalActivity>? _activities;
  int? _selected;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final today = clockNow();
    final monday = startOfWeek(today);
    final from = DateTime(
      monday.year,
      monday.month,
      monday.day - 7 * (widget.weeks - 1),
    );
    try {
      final rows = await (widget.repository ?? ActivitiesRepository()).getRange(
        isoDate(from),
        isoDate(today),
      );
      if (mounted) setState(() => _activities = rows);
    } catch (caughtError, caughtStack) {
      logCaught('progress_card', caughtError, caughtStack);
      if (mounted) setState(() => _activities = const []);
    }
  }

  String _hm(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return h > 0 ? '${h}h ${m}min' : '${m}min';
  }

  @override
  Widget build(BuildContext context) {
    final activities = _activities;
    if (activities == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final weeks = weeklyProgress(
      activities,
      clockNow(),
      weeks: widget.weeks,
      sport: _sport,
    );
    if (activities.isEmpty) return const SizedBox.shrink();
    final index = (_selected ?? weeks.length - 1).clamp(0, weeks.length - 1);
    final week = weeks[index];
    // Distance for one sport; time across sports (km of a swim and a ride
    // don't add up).
    final byTime = _sport == ProgressSport.all;
    final values = [
      for (final w in weeks) byTime ? w.seconds / 3600 : w.meters / 1000,
    ];
    final range =
        '${DateFormat.MMMd(locale).format(week.start)} – '
        '${DateFormat.yMMMd(locale).format(week.end)}';
    final color = _sport == ProgressSport.all
        ? scheme.primary
        : sportColor(_sport.name, scheme);

    Widget figure(String label, String value, String key) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            key: ValueKey(key),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    return SectionCard(
      key: const ValueKey('progress-card'),
      icon: Icons.show_chart,
      title: l10n.progressTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final s in ProgressSport.values)
                ChoiceChip(
                  key: ValueKey('progress-${s.name}'),
                  label: Text(switch (s) {
                    ProgressSport.all => l10n.progressAll,
                    ProgressSport.ride => l10n.sportRide,
                    ProgressSport.run => l10n.sportRun,
                    ProgressSport.swim => l10n.sportSwim,
                  }),
                  selected: _sport == s,
                  onSelected: (_) => setState(() => _sport = s),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            range,
            key: const ValueKey('progress-range'),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              figure(
                l10n.distanceLabel,
                '${(week.meters / 1000).toStringAsFixed(1)} km',
                'progress-distance',
              ),
              figure(
                l10n.progressElevation,
                '${week.elevation.round()} m',
                'progress-elevation',
              ),
              figure(l10n.durationLabel, _hm(week.seconds), 'progress-time'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.progressLastWeeks(widget.weeks),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (context, box) {
              void pick(Offset at) {
                final step = box.maxWidth / (weeks.length - 1);
                setState(
                  () => _selected = (at.dx / step).round().clamp(
                    0,
                    weeks.length - 1,
                  ),
                );
              }

              return Semantics(
                label: l10n.progressChartSemantics(range),
                child: GestureDetector(
                  key: const ValueKey('progress-chart'),
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => pick(d.localPosition),
                  onHorizontalDragUpdate: (d) => pick(d.localPosition),
                  child: CustomPaint(
                    size: Size(box.maxWidth, 120),
                    painter: _ProgressPainter(
                      values: values,
                      selected: index,
                      color: color,
                      grid: scheme.outlineVariant,
                      labelStyle: theme.textTheme.labelSmall!.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      unit: byTime ? 'h' : 'km',
                      surface: scheme.surface,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.values,
    required this.selected,
    required this.color,
    required this.grid,
    required this.labelStyle,
    required this.unit,
    required this.surface,
  });

  final List<double> values;
  final int selected;
  final Color color;
  final Color grid;
  final TextStyle labelStyle;
  final String unit;
  final Color surface;

  @override
  void paint(Canvas canvas, Size size) {
    final top = (values.fold<double>(
      0,
      (a, b) => a > b ? a : b,
    )).clamp(1.0, double.infinity);
    // Round the scale up to a tidy ceiling so the gridlines read well.
    final step = top <= 4 ? 1.0 : (top / 2 / 10).ceil() * 10.0;
    final ceiling = top <= 4 ? top.ceilToDouble() : step * 2;
    const pad = 8.0;
    final h = size.height - 2 * pad;
    Offset point(int i) => Offset(
      size.width * i / (values.length - 1),
      pad + h * (1 - values[i] / ceiling),
    );

    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final f in const [0.0, 0.5, 1.0]) {
      final y = pad + h * (1 - f);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    final label = TextPainter(
      text: TextSpan(
        text: '${ceiling.toStringAsFixed(0)} $unit',
        style: labelStyle,
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(size.width - label.width, 0));

    final line = Path()..moveTo(point(0).dx, point(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(point(i).dx, point(i).dy);
    }
    // Flat translucent area under the line (no gradient).
    final area = Path.from(line)
      ..lineTo(size.width, pad + h)
      ..lineTo(0, pad + h)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.14));
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
    for (var i = 0; i < values.length; i++) {
      final isSelected = i == selected;
      canvas.drawCircle(point(i), isSelected ? 7 : 3.5, Paint()..color = color);
      if (!isSelected) {
        canvas.drawCircle(point(i), 1.8, Paint()..color = surface);
      }
    }
    final at = point(selected);
    canvas.drawLine(
      Offset(at.dx, pad),
      Offset(at.dx, pad + h),
      Paint()
        ..color = color
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_ProgressPainter old) =>
      old.values != values ||
      old.selected != selected ||
      old.color != color ||
      old.unit != unit;
}
