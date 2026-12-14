part of 'stream_chart.dart';

/// The whole session as a thin strip with the zoom window highlighted;
/// tap or drag to move the window.
class _Overview extends StatelessWidget {
  const _Overview({
    required this.viewport,
    required this.points,
    required this.color,
    required this.track,
    required this.window,
  });

  final ChartViewport viewport;
  final List<(int, double)> points;
  final Color color;
  final Color track;
  final Color window;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        void move(double dx) {
          if (width <= 0) return;
          viewport.centerOn(
            (dx / width).clamp(0.0, 1.0).toDouble() * viewport.fullSpan,
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => move(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => move(d.localPosition.dx),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CustomPaint(
              size: Size(width, 34),
              painter: _OverviewPainter(
                points: points,
                length: viewport.length,
                lo: viewport.lo,
                hi: viewport.hi,
                color: color,
                track: track,
                window: window,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OverviewPainter extends CustomPainter {
  _OverviewPainter({
    required this.points,
    required this.length,
    required this.lo,
    required this.hi,
    required this.color,
    required this.track,
    required this.window,
  });

  final List<(int, double)> points;
  final int length;
  final double lo;
  final double hi;
  final Color color;
  final Color track;
  final Color window;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = track);
    if (length < 2 || points.length < 2) return;
    var min = points.first.$2, max = points.first.$2;
    for (final p in points) {
      min = math.min(min, p.$2);
      max = math.max(max, p.$2);
    }
    final span = max - min == 0 ? 1.0 : max - min;
    double x(num i) => i / (length - 1) * size.width;
    double y(double v) =>
        size.height - 4 - (v - min) / span * (size.height - 8);
    final path = Path()..moveTo(x(points.first.$1), y(points.first.$2));
    for (final p in points.skip(1)) {
      path.lineTo(x(p.$1), y(p.$2));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.8)
        ..strokeWidth = 1.2
        ..style = PaintingStyle.stroke,
    );
    final rect = Rect.fromLTRB(x(lo), 0, x(hi), size.height);
    canvas.drawRect(rect, Paint()..color = window.withValues(alpha: 0.16));
    canvas.drawRect(
      rect.deflate(0.75),
      Paint()
        ..color = window
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_OverviewPainter old) => true;
}

class _Scale {
  const _Scale(this.min, this.max, this.step);
  final double min;
  final double max;
  final double step;

  /// A scale over [lo]..[hi] on round numbers, about four steps.
  factory _Scale.nice(double lo, double hi) {
    if ((hi - lo).abs() < 1e-9) {
      lo -= 1;
      hi += 1;
    }
    final raw = (hi - lo) / 4;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final norm = raw / mag;
    final step =
        (norm <= 1
            ? 1
            : norm <= 2
            ? 2
            : norm <= 5
            ? 5
            : 10) *
        mag;
    return _Scale((lo / step).floor() * step, (hi / step).ceil() * step, step);
  }

  Iterable<double> get ticks sync* {
    for (var v = min; v <= max + step / 2; v += step) {
      yield v;
    }
  }
}

/// Exposed for tests: how many points a paint used.
class StreamChartPainter extends CustomPainter {
  StreamChartPainter({
    required this.series,
    required this.length,
    this.averages = const {},
    this.readoutValues = const {},
    this.readoutLabel,
    this.lo = 0,
    this.hi = 0,
    this.time,
    required this.intervals,
    required this.readout,
    required this.colorOf,
    required this.format,
    this.leftAxis = 0,
    this.rightAxis = 0,
    required this.band,
    required this.grid,
    required this.cursor,
    required this.surface,
    required this.labelStyle,
  });

  /// Downsampled points per drawn stream; the first is the primary one
  /// (left axis, filled, peak-marked), the second gets the right axis.
  final Map<String, List<(int, double)>> series;
  final int length;

  /// Mean of each stream over the visible window, drawn as a dashed line.
  final Map<String, double> averages;
  final Map<String, double?> readoutValues;
  final String? readoutLabel;

  /// Visible index window; `hi <= lo` means the whole session.
  final double lo;
  final double hi;
  final List<double?>? time;
  final List<SessionInterval> intervals;
  final int? readout;
  final Color Function(String) colorOf;
  final String Function(String type, double value) format;
  final double leftAxis;
  final double rightAxis;
  final Color band;
  final Color grid;
  final Color cursor;
  final Color surface;
  final TextStyle labelStyle;

  int get pointCount => series.values.fold(0, (n, s) => n + s.length);

  static const _timeSteps = [10, 30, 60, 120, 300, 600, 900, 1800, 3600, 7200];

  @override
  void paint(Canvas canvas, Size size) {
    if (length < 2) return;
    final plot = Rect.fromLTRB(
      leftAxis,
      8,
      size.width - rightAxis,
      size.height - 20,
    );
    if (plot.width <= 0 || plot.height <= 0) return;
    final from = hi > lo ? lo : 0.0;
    final span = hi > lo ? hi - lo : (length - 1).toDouble();
    double x(num i) => plot.left + (i - from) / span * plot.width;

    final entries = series.entries.where((e) => e.value.isNotEmpty).toList();
    final scales = <String, _Scale>{};
    for (final e in entries) {
      var min = e.value.first.$2, max = e.value.first.$2;
      for (final p in e.value) {
        min = math.min(min, p.$2);
        max = math.max(max, p.$2);
      }
      scales[e.key] = _Scale.nice(min, max);
    }
    double y(String type, double v) {
      final s = scales[type]!;
      return plot.bottom - (v - s.min) / (s.max - s.min) * plot.height;
    }

    // Primary gridlines and the left axis.
    final gridPaint = Paint()
      ..color = grid.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    if (entries.isNotEmpty) {
      final type = entries.first.key;
      for (final tick in scales[type]!.ticks) {
        final ty = y(type, tick);
        canvas.drawLine(
          Offset(plot.left, ty),
          Offset(plot.right, ty),
          gridPaint,
        );
        _axisLabel(
          canvas,
          format(type, tick),
          Offset(plot.left - 6, ty),
          colorOf(type),
          alignRight: true,
        );
      }
    }
    if (entries.length >= 2) {
      final type = entries[1].key;
      for (final tick in scales[type]!.ticks) {
        final ty = y(type, tick);
        canvas.drawLine(
          Offset(plot.right, ty),
          Offset(plot.right + 3, ty),
          Paint()
            ..color = colorOf(type)
            ..strokeWidth = 1,
        );
        _axisLabel(
          canvas,
          format(type, tick),
          Offset(plot.right + 6, ty),
          colorOf(type),
          alignRight: false,
        );
      }
    }

    canvas.save();
    canvas.clipRect(plot.inflate(0.5));

    for (final interval in intervals.where((i) => i.isWork)) {
      final r = Rect.fromLTRB(
        x(interval.start),
        plot.top,
        x(interval.end),
        plot.bottom,
      );
      canvas.drawRect(r, Paint()..color = band);
    }

    for (final (n, e) in entries.indexed) {
      final points = e.value;
      final color = colorOf(e.key);
      final path = Path()
        ..moveTo(x(points.first.$1), y(e.key, points.first.$2));
      for (final p in points.skip(1)) {
        path.lineTo(x(p.$1), y(e.key, p.$2));
      }
      if (n == 0) {
        final fill = Path.from(path)
          ..lineTo(x(points.last.$1), plot.bottom)
          ..lineTo(x(points.first.$1), plot.bottom)
          ..close();
        canvas.drawPath(
          fill,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: 0.22),
                color.withValues(alpha: 0.0),
              ],
            ).createShader(plot),
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..strokeWidth = 1.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      final avg = averages[e.key];
      if (avg != null && scales[e.key]!.max > avg && scales[e.key]!.min < avg) {
        drawDashedLine(
          canvas,
          Offset(plot.left, y(e.key, avg)),
          Offset(plot.right, y(e.key, avg)),
          Paint()
            ..color = color.withValues(alpha: 0.75)
            ..strokeWidth = 1,
        );
      }
    }
    canvas.restore();

    // Peak of the primary stream in view.
    if (entries.isNotEmpty) {
      final e = entries.first;
      var peak = e.value.first;
      for (final p in e.value) {
        if (p.$2 > peak.$2) peak = p;
      }
      final px = x(peak.$1);
      if (px >= plot.left && px <= plot.right) {
        final py = y(e.key, peak.$2);
        canvas.drawCircle(Offset(px, py), 3.5, Paint()..color = colorOf(e.key));
        canvas.drawCircle(
          Offset(px, py),
          3.5,
          Paint()
            ..color = surface
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5,
        );
        final tp = _tp(
          format(e.key, peak.$2),
          labelStyle.copyWith(
            color: colorOf(e.key),
            fontWeight: FontWeight.w700,
          ),
        );
        tp.paint(
          canvas,
          Offset(
            (px - tp.width / 2)
                .clamp(plot.left, plot.right - tp.width)
                .toDouble(),
            math.max(0.0, py - tp.height - 5),
          ),
        );
      }
    }

    // Time axis.
    final t0 = timeAtIndex(time, from);
    final t1 = timeAtIndex(time, from + span);
    final target = math.max(1, plot.width / 76);
    final step = _timeSteps.firstWhere(
      (s) => (t1 - t0) / s <= target,
      orElse: () => _timeSteps.last,
    );
    final tickPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var t = (t0 / step).ceil() * step; t <= t1; t += step) {
      final tx = x(indexAtTime(time, t.toDouble()));
      if (tx < plot.left || tx > plot.right) continue;
      canvas.drawLine(
        Offset(tx, plot.bottom),
        Offset(tx, plot.bottom + 3),
        tickPaint,
      );
      final tp = _tp(_tickLabel(t, step), labelStyle);
      tp.paint(
        canvas,
        Offset(
          (tx - tp.width / 2)
              .clamp(plot.left, size.width - tp.width)
              .toDouble(),
          plot.bottom + 4,
        ),
      );
    }

    // Crosshair, markers and the time chip.
    final r = readout;
    if (r != null) {
      final rx = x(r);
      if (rx >= plot.left && rx <= plot.right) {
        canvas.drawLine(
          Offset(rx, plot.top),
          Offset(rx, plot.bottom),
          Paint()
            ..color = cursor.withValues(alpha: 0.55)
            ..strokeWidth = 1,
        );
        for (final e in entries) {
          final v = readoutValues[e.key];
          if (v == null) continue;
          canvas.drawCircle(
            Offset(rx, y(e.key, v)),
            4.5,
            Paint()..color = surface,
          );
          canvas.drawCircle(
            Offset(rx, y(e.key, v)),
            3,
            Paint()..color = colorOf(e.key),
          );
        }
        final label = readoutLabel;
        if (label != null) {
          final tp = _tp(
            label,
            labelStyle.copyWith(color: surface, fontWeight: FontWeight.w700),
          );
          final chip = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              (rx - tp.width / 2 - 5)
                  .clamp(0.0, size.width - tp.width - 10)
                  .toDouble(),
              plot.bottom + 2,
              tp.width + 10,
              tp.height + 3,
            ),
            const Radius.circular(8),
          );
          canvas.drawRRect(chip, Paint()..color = cursor);
          tp.paint(canvas, chip.outerRect.topLeft + const Offset(5, 1.5));
        }
      }
    }
  }

  static String _tickLabel(int seconds, int step) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    if (seconds >= 3600) return '$h:${two(m)}';
    return step < 60 ? '$m:${two(s)}' : '${seconds ~/ 60} min';
  }

  void _axisLabel(
    Canvas canvas,
    String text,
    Offset anchor,
    Color color, {
    required bool alignRight,
  }) {
    final tp = _tp(text, labelStyle.copyWith(color: color));
    tp.paint(
      canvas,
      Offset(
        alignRight ? anchor.dx - tp.width : anchor.dx,
        anchor.dy - tp.height / 2,
      ),
    );
  }

  TextPainter _tp(String text, TextStyle style) => TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(StreamChartPainter old) => true;
}
