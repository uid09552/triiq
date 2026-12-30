import 'package:material_ui/material_ui.dart';

/// Scrolls normally, but slows noticeably where one week ends and the next
/// begins, so the crossing is felt.
class WeekBrakePhysics extends ScrollPhysics {
  const WeekBrakePhysics({required this.boundaries, super.parent});

  /// The scroll offsets where a week starts, read while scrolling.
  final Iterable<double> Function() boundaries;

  /// Within this distance of a boundary a finger moves the list less.
  static const zone = 48.0;
  static const dragFactor = 0.55;

  /// What is left of a fling's speed after it crosses a boundary.
  static const flingFactor = 0.35;

  @override
  WeekBrakePhysics applyTo(ScrollPhysics? ancestor) =>
      WeekBrakePhysics(boundaries: boundaries, parent: buildParent(ancestor));

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    final base = super.applyPhysicsToUserOffset(position, offset);
    final near = boundaries().any((b) => (b - position.pixels).abs() < zone);
    return near ? base * dragFactor : base;
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final base = super.createBallisticSimulation(position, velocity);
    if (base == null) return null;
    return WeekBrakeSimulation(base, position.pixels, boundaries);
  }
}

/// Follows a fling until it crosses a boundary, then carries on from there
/// with a fraction of the speed.
class WeekBrakeSimulation extends Simulation {
  WeekBrakeSimulation(this._current, this._last, this.boundaries)
    : super(tolerance: _current.tolerance);

  final Iterable<double> Function() boundaries;
  Simulation _current;
  double _last;
  double _start = 0;

  @override
  double x(double time) {
    var position = _current.x(time - _start);
    for (final b in boundaries()) {
      // Strictly between the last position and this one.
      if ((b - _last) * (position - b) <= 0) continue;
      final speed = _current.dx(time - _start) * WeekBrakePhysics.flingFactor;
      _current = ClampingScrollSimulation(position: b, velocity: speed);
      _start = time;
      position = b;
      break;
    }
    return _last = position;
  }

  @override
  double dx(double time) => _current.dx(time - _start);

  @override
  bool isDone(double time) => _current.isDone(time - _start);
}
