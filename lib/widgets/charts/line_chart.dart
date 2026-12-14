import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

import 'chart_overview.dart';
import 'chart_theme.dart';
import 'chart_viewport.dart';
import '../../theme/design_tokens.dart';

part 'line_chart_painter.dart';

/// One line on a [MetricLineChart]. `null` entries are gaps — a day with no
/// wellness record is not a zero, and joining across it would draw a slope
/// that never happened.
class ChartSeries {
  const ChartSeries({
    required this.label,
    required this.color,
    required this.values,
    this.fill = false,
    this.strokeWidth = 2.2,
    this.opacity = 1,
    this.markExtremes = false,
    this.average = true,
    this.dashed = false,
  });

  /// Draw the line dashed — a second cue besides colour, e.g. Compare's B.
  final bool dashed;

  final String label;
  final Color color;
  final List<double?> values;

  /// Shade the area under the line — for the one series that carries the
  /// chart (CTL under ATL, say).
  final bool fill;

  /// Line width; thin and translucent for a raw series under its rolling
  /// average.
  final double strokeWidth;
  final double opacity;

  /// Mark the lowest and highest point in view with labelled dots.
  final bool markExtremes;

  /// Whether this series gets a dashed average line (when the chart shows
  /// averages at all).
  final bool average;
}

/// A horizontal band across a [MetricLineChart], e.g. mean ± one standard
/// deviation.
class ChartBand {
  const ChartBand({required this.low, required this.high, required this.color});

  final double low;
  final double high;
  final Color color;
}

/// An interactive multi-series line chart, painted by hand for the same
/// reason [SimpleBarChart] is.
///
/// Pinch (or double tap, or Ctrl + wheel) zooms into the x-axis and the
/// y-scale refits to what is on screen; one finger scrubs a tooltip, or pans
/// once zoomed. Each series gets a dashed average line over the visible
/// window, and curves are smoothed monotonically so they never overshoot.
///
/// D3-style extras: a mouse over the chart shows a crosshair with every
/// series' value at that point (without changing the selection); with
/// [overview] a small context chart underneath brushes the visible window;
/// with [brushZoom] hold-and-drag on the plot brushes a range to zoom to;
/// series draw in one after another on first show ([animate], skipped when
/// the platform asks for reduced motion); [hiddenSeries] hides series by
/// label, e.g. from a tappable [ChartLegend].
///
/// All series share one y-scale, so they must be commensurable (CTL/ATL/TSB
/// are; CTL and heart rate are not — give those separate charts).
class MetricLineChart extends StatefulWidget {
  const MetricLineChart({
    super.key,
    required this.series,
    required this.labels,
    this.selectedIndex,
    this.onSelect,
    this.labelEvery = 7,
    this.zeroLine = false,
    this.showAverage = true,
    this.smooth = true,
    this.zoomable = true,
    this.formatValue,
    this.viewport,
    this.band,
    this.semanticsLabel,
    this.overview = false,
    this.brushZoom = false,
    this.animate = true,
    this.hiddenSeries = const {},
  });

  /// Show a small context chart under the plot to brush the visible window.
  final bool overview;

  /// Hold and drag on the plot to brush a range to zoom to.
  final bool brushZoom;

  /// Staggered entry animation on first show (never with reduced motion).
  final bool animate;

  /// Labels of series not to draw (and not to scale to).
  final Set<String> hiddenSeries;

  /// What a screen reader says; a summary of each series by default.
  final String? semanticsLabel;

  /// Share the zoom window with other charts so they pan and zoom together;
  /// the chart keeps its own when null.
  final ChartViewport? viewport;

  /// A shaded band behind the lines.
  final ChartBand? band;

  final List<ChartSeries> series;

  /// One x-axis label per data point; only every [labelEvery]-th is drawn
  /// (more as you zoom in).
  final List<String> labels;

  /// Externally controlled selection; when null the chart keeps its own.
  final int? selectedIndex;
  final ValueChanged<int>? onSelect;
  final int labelEvery;

  /// Draw a rule at y = 0 — meaningful for TSB and ramp rate, which cross it.
  final bool zeroLine;

  /// Dashed average line per series, over the visible window.
  final bool showAverage;
  final bool smooth;
  final bool zoomable;

  /// Formats axis, average and tooltip values.
  final String Function(double value)? formatValue;

  @override
  State<MetricLineChart> createState() => _MetricLineChartState();
}

class _MetricLineChartState extends State<MetricLineChart>
    with SingleTickerProviderStateMixin {
  final _ownViewport = ChartViewport();
  late final AnimationController _entry = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );
  bool _entryStarted = false;
  int? _selected;

  /// Where the mouse is, for the hover crosshair; null when it isn't over.
  int? _hover;

  ChartViewport get _viewport => widget.viewport ?? _ownViewport;

  int get _length => widget.series.fold(
    0,
    (max, s) => s.values.length > max ? s.values.length : max,
  );

  @override
  void initState() {
    super.initState();
    _viewport.setLength(_length);
  }

  @override
  void didUpdateWidget(MetricLineChart old) {
    super.didUpdateWidget(old);
    _viewport.setLength(_length);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_entryStarted) return;
    _entryStarted = true;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.animate || reduce) {
      _entry.value = 1;
    } else {
      _entry.forward();
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    _ownViewport.dispose();
    super.dispose();
  }

  void _hoverAt(PointerEvent e, double width) {
    if (e.kind != PointerDeviceKind.mouse || _length == 0) return;
    final plot = width - _LineChartPainter.axisWidth;
    if (plot <= 0) return;
    final fraction = (e.localPosition.dx - _LineChartPainter.axisWidth) / plot;
    final index = _viewport.indexAt(fraction).round().clamp(0, _length - 1);
    if (index != _hover) setState(() => _hover = index);
  }

  @override
  Widget build(BuildContext context) {
    final chart = ChartTheme.of(context);
    final l10n = chartL10n(context);
    final format = widget.formatValue ?? _LineChartPainter.formatAxis;
    final selected = widget.selectedIndex ?? _selected;
    final visible = [
      for (final s in widget.series)
        if (!widget.hiddenSeries.contains(s.label)) s,
    ];

    final plot = Semantics(
      container: true,
      label: widget.semanticsLabel ?? lineChartSummary(l10n, visible, format),
      value: selected == null || selected >= widget.labels.length
          ? null
          : l10n.a11yChartSelected(
              widget.labels[selected],
              [
                for (final s in visible)
                  if (selected < s.values.length && s.values[selected] != null)
                    '${s.label} ${format(s.values[selected]!)}',
              ].join(', '),
            ),
      liveRegion: selected != null,
      child: LayoutBuilder(
        builder: (context, constraints) => MouseRegion(
          onHover: (e) => _hoverAt(e, constraints.maxWidth),
          onExit: (_) {
            if (_hover != null) setState(() => _hover = null);
          },
          child: ChartInteraction(
            viewport: _viewport,
            plotLeft: _LineChartPainter.axisWidth,
            zoomable: widget.zoomable,
            brushable: widget.brushZoom,
            onSelectAt: (index) {
              setState(() => _selected = index);
              widget.onSelect?.call(index);
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                ListenableBuilder(
                  listenable: Listenable.merge([_viewport, _entry]),
                  builder: (context, _) => CustomPaint(
                    painter: _LineChartPainter(
                      series: visible,
                      labels: widget.labels,
                      selected: _hover ?? selected,
                      reveal: _entry.value,
                      labelEvery: widget.labelEvery,
                      zeroLine: widget.zeroLine,
                      showAverage: widget.showAverage,
                      smooth: widget.smooth,
                      lo: _viewport.lo,
                      hi: _viewport.hi,
                      zoomed: _viewport.isZoomed,
                      band: widget.band,
                      format:
                          widget.formatValue ?? _LineChartPainter.formatAxis,
                      gridColor: chart.grid,
                      selectionColor: chart.selection,
                      bubbleColor: chart.tooltip,
                      bubbleBorder: chart.tooltipBorder,
                      textColor: chart.text,
                      surface: chart.surface,
                      labelStyle: chart.labelStyle,
                    ),
                  ),
                ),
                if (widget.zoomable)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: ZoomResetButton(viewport: _viewport),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!widget.overview || !widget.zoomable) return plot;
    final lead = visible.isNotEmpty ? visible.first : widget.series.firstOrNull;
    return Column(
      children: [
        Expanded(child: plot),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: _LineChartPainter.axisWidth),
          child: ChartOverview(
            viewport: _viewport,
            values: lead?.values ?? const [],
            labels: widget.labels,
            color: lead?.color,
          ),
        ),
      ],
    );
  }
}

/// The app's strings for a chart, English when a bare test app has none.
AppLocalizations chartL10n(BuildContext context) =>
    AppLocalizations.of(context) ?? lookupAppLocalizations(const Locale('en'));

/// "CTL: latest 64, +3 over the range. ATL: …" — what the lines say.
String lineChartSummary(
  AppLocalizations l10n,
  List<ChartSeries> series,
  String Function(double) format,
) {
  final parts = <String>[];
  for (final s in series) {
    final known = [
      for (final v in s.values)
        ?v,
    ];
    if (known.isEmpty) continue;
    final change = known.last - known.first;
    final sign = change > 0 ? '+' : (change < 0 ? '−' : '±');
    parts.add(
      l10n.a11yChartSeries(
        s.label,
        format(known.last),
        '$sign${format(change.abs())}',
      ),
    );
  }
  return parts.isEmpty ? l10n.a11yChartNoData : parts.join('. ');
}

/// [source] as dashes of [dash] with [gap] between, for a dashed series.
Path dashPath(Path source, {double dash = 7, double gap = 5}) {
  final out = Path();
  for (final metric in source.computeMetrics()) {
    var d = 0.0;
    while (d < metric.length) {
      out.addPath(
        metric.extractPath(d, math.min(d + dash, metric.length)),
        Offset.zero,
      );
      d += dash + gap;
    }
  }
  return out;
}

/// The colour key under a [MetricLineChart] — a dot and a label per series.
///
/// With [onToggle] every entry is a toggle button: tap to hide or show that
/// series (pass the same set as the chart's `hiddenSeries`); hidden entries
/// are dimmed and struck through, so the state is not shown by colour alone.
class ChartLegend extends StatelessWidget {
  const ChartLegend({
    super.key,
    required this.series,
    this.hidden = const {},
    this.onToggle,
  });

  final List<ChartSeries> series;

  /// Labels of the series currently hidden.
  final Set<String> hidden;

  /// Called with a series' label when its entry is tapped.
  final ValueChanged<String>? onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = chartL10n(context);
    final toggle = onToggle;
    return Wrap(
      spacing: toggle == null ? 16 : 4,
      runSpacing: 4,
      children: [
        for (final s in series)
          () {
            final off = hidden.contains(s.label);
            final entry = Opacity(
              opacity: off ? 0.4 : 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (s.dashed)
                    // Dashes in the legend too, so it matches the line.
                    Row(
                      key: const ValueKey('legend-dashed'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 2; i++)
                          Container(
                            width: 6,
                            height: 3,
                            margin: const EdgeInsets.only(right: 2),
                            color: s.color,
                          ),
                      ],
                    )
                  else
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: s.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      s.label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        decoration: off ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ],
              ),
            );
            if (toggle == null) return entry;
            return Semantics(
              button: true,
              toggled: !off,
              label: off
                  ? l10n.chartSeriesHidden(s.label)
                  : l10n.chartSeriesShown(s.label),
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey('legend-${s.label}'),
                borderRadius: BorderRadius.circular(12),
                onTap: () => toggle(s.label),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Align(widthFactor: 1, child: entry),
                  ),
                ),
              ),
            );
          }(),
      ],
    );
  }
}
