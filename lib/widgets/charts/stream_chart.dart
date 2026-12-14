import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../evaluation/session_streams.dart';
import 'chart_theme.dart';
import 'chart_viewport.dart';
import '../../theme/design_tokens.dart';

part 'stream_chart_painter.dart';

/// Min-max downsampling: [values] split into [buckets] runs, each kept as
/// its lowest and highest sample (in time order) so spikes survive. Returns
/// `(index, value)` pairs, at most `2 * buckets` of them, nulls skipped. A
/// six-hour ride (21,600 samples) paints as ~1,200 points instead.
List<(int, double)> downsample(List<double?> values, int buckets) {
  final out = <(int, double)>[];
  if (values.isEmpty || buckets <= 0) return out;
  if (values.length <= buckets * 2) {
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v != null) out.add((i, v));
    }
    return out;
  }
  final size = values.length / buckets;
  for (var b = 0; b < buckets; b++) {
    final from = (b * size).floor();
    final to = math.min(values.length, ((b + 1) * size).floor());
    int? minI, maxI;
    for (var i = from; i < to; i++) {
      final v = values[i];
      if (v == null) continue;
      if (minI == null || v < values[minI]!) minI = i;
      if (maxI == null || v > values[maxI]!) maxI = i;
    }
    if (minI == null || maxI == null) continue;
    if (minI == maxI) {
      out.add((minI, values[minI]!));
    } else {
      final (a, c) = minI < maxI ? (minI, maxI) : (maxI, minI);
      out
        ..add((a, values[a]!))
        ..add((c, values[c]!));
    }
  }
  return out;
}

/// A colour per stream type, readable in light and dark.
Color streamColor(String type, ColorScheme scheme) => switch (type) {
  'watts' => DesignData.power(scheme.brightness == Brightness.dark),
  'heartrate' => DesignData.heart(scheme.brightness == Brightness.dark),
  'velocity_smooth' => DesignData.speed(scheme.brightness == Brightness.dark),
  'cadence' => scheme.tertiary,
  'altitude' => scheme.outline,
  _ => scheme.secondary,
};

/// A trailing-and-leading rolling mean of [values] over [window] samples
/// (gaps stay gaps) — power at 1 Hz is too jagged to read, 30 s is not.
List<double?> rollingMean(List<double?> values, int window) {
  if (window <= 1 || values.isEmpty) return values;
  final n = values.length;
  final sum = List<double>.filled(n + 1, 0);
  final count = List<int>.filled(n + 1, 0);
  for (var i = 0; i < n; i++) {
    final v = values[i];
    sum[i + 1] = sum[i] + (v ?? 0);
    count[i + 1] = count[i] + (v == null ? 0 : 1);
  }
  final half = window ~/ 2;
  return [
    for (var i = 0; i < n; i++)
      if (values[i] == null)
        null
      else
        (sum[math.min(n, i + half + 1)] - sum[math.max(0, i - half)]) /
            (count[math.min(n, i + half + 1)] - count[math.max(0, i - half)]),
  ];
}

/// Seconds at (fractional) sample [index], from the `time` stream, or the
/// index itself when there is none.
double timeAtIndex(List<double?>? time, double index) {
  if (time == null || time.isEmpty) return index;
  final i = index.floor().clamp(0, time.length - 1);
  final a = time[i] ?? i.toDouble();
  final b = time[math.min(i + 1, time.length - 1)] ?? a;
  return a + (b - a) * (index - i);
}

/// The (fractional) sample index at [seconds] — the inverse of
/// [timeAtIndex], by binary search.
double indexAtTime(List<double?>? time, double seconds) {
  if (time == null || time.isEmpty) return seconds;
  double t(int i) => time[i] ?? i.toDouble();
  var lo = 0;
  var hi = time.length - 1;
  while (lo < hi) {
    final mid = (lo + hi) ~/ 2;
    if (t(mid) < seconds) {
      lo = mid + 1;
    } else {
      hi = mid;
    }
  }
  if (lo == 0) return 0;
  final a = t(lo - 1);
  final b = t(lo);
  return b == a ? lo.toDouble() : lo - 1 + (seconds - a) / (b - a);
}

String clockLabel(int seconds) {
  final h = seconds ~/ 3600;
  final m = (seconds % 3600) ~/ 60;
  final s = seconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// Time series of one session: each selected stream on its own scale (watts
/// and bpm don't share an axis) with labelled axes — the first stream on the
/// left, the second on the right — a time axis, work intervals as shaded
/// bands, dashed averages, a peak marker, and a press/drag crosshair.
///
/// Pinch, double tap, Ctrl + wheel or the + / − buttons zoom the time axis;
/// one finger pans once zoomed, and an overview strip under the chart shows
/// and moves the window. Painted by hand like the app's other charts,
/// downsampled before painting.
class StreamChart extends StatefulWidget {
  const StreamChart({
    super.key,
    required this.streams,
    required this.visible,
    required this.format,
    this.height = 240,
    this.smoothSeconds = 0,
    this.viewport,
    this.onCursorSeconds,
    this.semanticsLabel,
  });

  /// What a screen reader says about the chart (the streams drawn).
  final String? semanticsLabel;

  final SessionStreams streams;

  /// Told the elapsed seconds under the pointer (tap, drag or mouse hover),
  /// e.g. to mark the same moment on a map.
  final ValueChanged<double>? onCursorSeconds;

  /// Stream types to draw, in [SessionStreams.drawable] order.
  final Set<String> visible;

  /// A stream's value at the readout, formatted with its unit.
  final String Function(String type, double value) format;
  final double height;

  /// Rolling-mean window applied to what is drawn (0 = raw). Averages and
  /// the readout always use the raw samples.
  final int smoothSeconds;

  /// Share the zoom window with the surrounding screen (e.g. to zoom to an
  /// interval); the chart makes its own when null.
  final ChartViewport? viewport;

  /// Points per drawn series, roughly; see [downsample].
  static const buckets = 600;

  /// Streams smoothing makes sense for (altitude is already smooth).
  static const smoothable = {
    'watts',
    'heartrate',
    'velocity_smooth',
    'cadence',
  };

  @override
  State<StreamChart> createState() => _StreamChartState();
}

class _StreamChartState extends State<StreamChart> {
  static const _axisWidth = 54.0;

  int? _readout;
  final _ownViewport = ChartViewport();
  Map<String, List<double?>> _drawn = const {};

  ChartViewport get _vp => widget.viewport ?? _ownViewport;

  int get _length {
    var n = 0;
    for (final s in widget.streams.series.values) {
      n = math.max(n, s.length);
    }
    return n;
  }

  /// Seconds per sample, for turning a smoothing window into samples.
  double get _dt {
    final t = widget.streams.time;
    if (t == null || t.length < 2) return 1;
    final first = t.first, last = t.last;
    if (first == null || last == null || last <= first) return 1;
    return (last - first) / (t.length - 1);
  }

  void _rebuildSmoothed() {
    final window = widget.smoothSeconds <= 0
        ? 0
        : math.max(1, (widget.smoothSeconds / _dt).round());
    _drawn = {
      for (final e in widget.streams.series.entries)
        e.key: StreamChart.smoothable.contains(e.key)
            ? rollingMean(e.value, window)
            : e.value,
    };
  }

  @override
  void initState() {
    super.initState();
    _vp.setLength(_length);
    _rebuildSmoothed();
  }

  @override
  void didUpdateWidget(StreamChart old) {
    super.didUpdateWidget(old);
    _vp.setLength(_length);
    if (old.streams != widget.streams ||
        old.smoothSeconds != widget.smoothSeconds) {
      _rebuildSmoothed();
    }
  }

  @override
  void dispose() {
    _ownViewport.dispose();
    super.dispose();
  }

  String _clock(int index) =>
      clockLabel(timeAtIndex(widget.streams.time, index.toDouble()).round());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final chart = ChartTheme.of(context);
    final vp = _vp;
    final types = [
      for (final t in widget.streams.drawable)
        if (widget.visible.contains(t)) t,
    ];
    final readout = _readout;
    final leftW = types.isEmpty ? 0.0 : _axisWidth;
    final rightW = types.length >= 2 ? _axisWidth : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListenableBuilder(
          listenable: vp,
          builder: (context, _) {
            final start = vp.lo.floor();
            final end = vp.hi.ceil();
            final averages = <String, double>{
              for (final t in types)
                t: ?_average(widget.streams.series[t]!, start, end),
            };
            return SizedBox(
              height: 36,
              child: Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: readout == null
                    ? [
                        if (vp.isZoomed)
                          Text(
                            '${clockLabel(timeAtIndex(widget.streams.time, vp.lo).round())}'
                            ' – '
                            '${clockLabel(timeAtIndex(widget.streams.time, vp.hi).round())}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        for (final t in types)
                          if (averages[t] != null)
                            Text(
                              'Ø ${widget.format(t, averages[t]!)}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: streamColor(t, scheme),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                      ]
                    : [
                        Text(
                          _clock(readout),
                          style: theme.textTheme.labelMedium,
                        ),
                        for (final t in types)
                          if (readout < widget.streams.series[t]!.length &&
                              widget.streams.series[t]![readout] != null)
                            Text(
                              widget.format(
                                t,
                                widget.streams.series[t]![readout]!,
                              ),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: streamColor(t, scheme),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                      ],
              ),
            );
          },
        ),
        ChartInteraction(
          viewport: vp,
          plotLeft: leftW,
          plotRight: rightW,
          hoverSelects: true,
          onSelectAt: (i) {
            setState(() => _readout = i);
            final cb = widget.onCursorSeconds;
            final time = widget.streams.time;
            if (cb != null && time != null && i < time.length) {
              final t = time[i];
              if (t != null) cb(t);
            }
          },
          child: Semantics(
            container: true,
            label: widget.semanticsLabel,
            child: SizedBox(
              height: widget.height,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ListenableBuilder(
                    listenable: vp,
                    builder: (context, _) {
                      final start = vp.lo.floor();
                      final end = math.min(_length - 1, vp.hi.ceil());
                      return CustomPaint(
                        key: const ValueKey('stream-chart-paint'),
                        painter: StreamChartPainter(
                          series: {
                            for (final t in types)
                              t: _window(_drawn[t]!, start, end),
                          },
                          averages: {
                            for (final t in types)
                              t: ?_average(widget.streams.series[t]!, start, end),
                          },
                          readoutValues: {
                            if (readout != null)
                              for (final t in types)
                                if (readout < widget.streams.series[t]!.length)
                                  t: widget.streams.series[t]![readout],
                          },
                          readoutLabel: readout == null
                              ? null
                              : _clock(readout),
                          length: _length,
                          lo: vp.lo,
                          hi: vp.hi,
                          time: widget.streams.time,
                          intervals: widget.streams.intervals,
                          readout: readout,
                          colorOf: (t) => streamColor(t, scheme),
                          format: widget.format,
                          leftAxis: leftW,
                          rightAxis: rightW,
                          band: chart.primary.withValues(alpha: 0.09),
                          grid: chart.grid,
                          cursor: chart.text,
                          surface: chart.surface,
                          labelStyle: chart.labelStyle,
                        ),
                      );
                    },
                  ),
                  Positioned(
                    top: 2,
                    left: leftW + 4,
                    child: ZoomControls(viewport: vp),
                  ),
                ],
              ),
            ),
          ),
        ),
        ListenableBuilder(
          listenable: vp,
          builder: (context, _) => vp.isZoomed && types.isNotEmpty
              ? Padding(
                  padding: EdgeInsets.fromLTRB(leftW, 6, rightW, 0),
                  child: _Overview(
                    viewport: vp,
                    points: downsample(_drawn[types.first]!, 240),
                    color: streamColor(types.first, scheme),
                    track: chart.track,
                    window: chart.brush,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  /// The downsampled points of [values] within [start]..[end], keeping
  /// their absolute indices.
  static List<(int, double)> _window(List<double?> values, int start, int end) {
    if (values.isEmpty) return const [];
    final from = start.clamp(0, values.length - 1);
    final to = end.clamp(from, values.length - 1);
    return [
      for (final (i, v) in downsample(
        values.sublist(from, to + 1),
        StreamChart.buckets,
      ))
        (i + from, v),
    ];
  }

  static double? _average(List<double?> values, int start, int end) {
    var sum = 0.0;
    var n = 0;
    for (var i = math.max(0, start); i <= end && i < values.length; i++) {
      final v = values[i];
      if (v == null) continue;
      sum += v;
      n++;
    }
    return n == 0 ? null : sum / n;
  }
}
