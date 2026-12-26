/// Frequent segments: stretches of road or path that several activities of one
/// sport cover in the same direction, found from their GPS tracks alone, and
/// how fast each activity was over them.
///
/// Every track is resampled to even spacing. For each "seed" track, runs of
/// neighbouring samples of other tracks are chained; the best windows of the
/// fixed lengths are then chosen greedily, and each one is verified and timed
/// by a second, independent pass-finder. Nothing here touches the network or
/// the database, so it runs in an isolate.
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'activity_route.dart' show RoutePoint;

enum SegmentSport { run, ride }

/// The distances (m) one sport is matched with.
class SegmentConfig {
  const SegmentConfig({
    required this.spacing,
    required this.tolerance,
    required this.maxGap,
    required this.lengths,
  });

  final double spacing, tolerance, maxGap;

  /// Ascending; the last is the hard maximum.
  final List<double> lengths;

  static const run = SegmentConfig(
    spacing: 20,
    tolerance: 35,
    maxGap: 60,
    lengths: [400, 600, 800, 1000],
  );

  /// The tolerance is wide on purpose: a long ride thinned to 1200 points has
  /// over 100 m between them, so the chords cut bends.
  static const ride = SegmentConfig(
    spacing: 40,
    tolerance: 60,
    maxGap: 160,
    lengths: [1000, 1500, 2000, 3000, 4000, 5000],
  );

  static SegmentConfig of(SegmentSport sport) =>
      sport == SegmentSport.run ? run : ride;
}

/// How many activities are compared.
const segmentPoolSize = 50;

/// Different activities a stretch needs to count as a segment.
const minEfforts = 2;
const maxSegmentsPerActivity = 2;
const maxSegmentsPerSport = 50;

/// Headings within 60° of each other; rejects the opposite direction.
const minHeadingCos = 0.5;

/// The share of a new segment that may overlap earlier ones.
const maxReuse = 0.2;

/// The share of a segment a pass must cover, and how far its length may be off.
const minCoverage = 0.9;
const maxLengthError = 0.1;

/// Points closer than this to the last kept one are GPS jitter at a stop.
const _minStep = 8.0;
const _earthRadius = 6371008.8;
const _cellStride = 33554432;

/// One activity's track, as handed to [detectSegments].
class SegmentTrack {
  SegmentTrack({
    required this.id,
    required this.sport,
    required this.lat,
    required this.lng,
    required this.time,
  });

  final String id;
  final SegmentSport sport;
  final Float64List lat, lng;

  /// Elapsed seconds of each point.
  final Float64List time;
}

/// One activity's fastest pass over a segment.
class SegmentEffort {
  const SegmentEffort({
    required this.activityId,
    required this.startSeconds,
    required this.seconds,
  });

  final String activityId;

  /// Elapsed seconds into the activity at which the pass began.
  final double startSeconds;

  /// Elapsed time over the segment, stops included.
  final double seconds;

  Map<String, dynamic> toJson() => {
    'id': activityId,
    'start': startSeconds,
    'seconds': seconds,
  };

  factory SegmentEffort.fromJson(Map<String, dynamic> j) => SegmentEffort(
    activityId: j['id'] as String,
    startSeconds: (j['start'] as num).toDouble(),
    seconds: (j['seconds'] as num).toDouble(),
  );
}

class FrequentSegment {
  const FrequentSegment({
    required this.sport,
    required this.length,
    required this.points,
    required this.efforts,
  });

  final SegmentSport sport;

  /// Metres.
  final double length;
  final List<RoutePoint> points;

  /// Fastest first, one per activity.
  final List<SegmentEffort> efforts;

  /// m/s.
  double speedOf(SegmentEffort e) => length / e.seconds;

  SegmentEffort? effortOf(String activityId) {
    for (final e in efforts) {
      if (e.activityId == activityId) return e;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'sport': sport.name,
    'length': length,
    'lat': [for (final p in points) p.lat],
    'lng': [for (final p in points) p.lng],
    'efforts': [for (final e in efforts) e.toJson()],
  };

  factory FrequentSegment.fromJson(Map<String, dynamic> j) {
    final lat = (j['lat'] as List).cast<num>();
    final lng = (j['lng'] as List).cast<num>();
    return FrequentSegment(
      sport: SegmentSport.values.byName(j['sport'] as String),
      length: (j['length'] as num).toDouble(),
      points: [
        for (var i = 0; i < lat.length; i++)
          RoutePoint(lat[i].toDouble(), lng[i].toDouble()),
      ],
      efforts: [
        for (final e in j['efforts'] as List)
          SegmentEffort.fromJson(e as Map<String, dynamic>),
      ],
    );
  }
}

/// The frequent segments of [tracks], newest first as the caller's order, each
/// sport matched on its own. Ordered by sport, then by how many activities
/// cover them, then by length. Deterministic.
List<FrequentSegment> detectSegments(List<SegmentTrack> tracks) => [
  for (final sport in SegmentSport.values)
    ..._SportDetector(SegmentConfig.of(sport), sport, [
      for (final t in tracks)
        if (t.sport == sport) ?_Samples.of(t, SegmentConfig.of(sport)),
    ]).detect(),
];

/// A track resampled every `spacing` metres. x / y are Mercator metres, so a
/// real distance is the Mercator one times [cosLat].
class _Samples {
  _Samples(this.id, int n, this.cosLat)
    : x = Float64List(n),
      y = Float64List(n),
      t = Float64List(n),
      lat = Float64List(n),
      lng = Float64List(n),
      hx = Float64List(n),
      hy = Float64List(n);

  final String id;
  final double cosLat;
  final Float64List x, y, t, lat, lng;

  /// Unit heading at each sample.
  final Float64List hx, hy;

  int get length => x.length;

  /// Null when the track is shorter than the shortest segment.
  static _Samples? of(SegmentTrack track, SegmentConfig config) {
    const rad = math.pi / 180;
    final lat = <double>[], lng = <double>[], time = <double>[];
    final along = <double>[];
    final n = math.min(
      math.min(track.lat.length, track.lng.length),
      track.time.length,
    );
    for (var i = 0; i < n; i++) {
      if (lat.isEmpty) {
        along.add(0);
      } else {
        if (track.time[i] <= time.last) continue;
        final dx =
            (track.lng[i] - lng.last) *
            rad *
            math.cos((track.lat[i] + lat.last) / 2 * rad);
        final dy = (track.lat[i] - lat.last) * rad;
        final d = math.sqrt(dx * dx + dy * dy) * _earthRadius;
        if (d < _minStep) continue;
        along.add(along.last + d);
      }
      lat.add(track.lat[i]);
      lng.add(track.lng[i]);
      time.add(track.time[i]);
    }
    if (lat.length < 2 || along.last < config.lengths.first) return null;

    final count = (along.last / config.spacing).floor() + 1;
    final meanLat = lat.reduce((a, b) => a + b) / lat.length;
    final out = _Samples(
      track.id,
      count,
      math.max(math.cos(meanLat * rad), .2),
    );
    var k = 0;
    for (var i = 0; i < count; i++) {
      final at = i * config.spacing;
      while (k < along.length - 2 && along[k + 1] < at) {
        k++;
      }
      final f = ((at - along[k]) / (along[k + 1] - along[k])).clamp(0.0, 1.0);
      final a = lat[k] + (lat[k + 1] - lat[k]) * f;
      final b = lng[k] + (lng[k + 1] - lng[k]) * f;
      out.lat[i] = a;
      out.lng[i] = b;
      out.t[i] = time[k] + (time[k + 1] - time[k]) * f;
      out.x[i] = _earthRadius * b * rad;
      out.y[i] =
          _earthRadius *
          math.log(math.tan(math.pi / 4 + a.clamp(-85, 85) * rad / 2));
    }
    for (var i = 0; i < count; i++) {
      final a = math.max(i - 1, 0), b = math.min(i + 1, count - 1);
      final dx = out.x[b] - out.x[a], dy = out.y[b] - out.y[a];
      final d = math.sqrt(dx * dx + dy * dy);
      if (d > 0) {
        out.hx[i] = dx / d;
        out.hy[i] = dy / d;
      }
    }
    return out;
  }
}

/// A run of seed samples [start]..[end] that track [other] follows.
class _Span {
  const _Span(this.other, this.start, this.end);

  final int other, start, end;
}

/// A [_Span] being built.
class _Chain {
  _Chain(this.other, this.aStart, this.bLast, this.pending, this.pendingDist)
    : aLast = -1;

  final int other, aStart;

  /// The last matched seed sample and the other track's sample for it.
  int aLast, bLast;

  /// The nearest match of the current step, or -1.
  int pending;
  double pendingDist;
}

class _Window {
  const _Window(this.seed, this.start, this.samples, this.score);

  final int seed, start;

  /// Spacings in the window (it has one more sample than that).
  final int samples;
  final int score;
}

class _Pass {
  const _Pass(this.startSeconds, this.seconds);

  final double startSeconds, seconds;
}

class _SportDetector {
  _SportDetector(this.config, this.sport, this.tracks);

  final SegmentConfig config;
  final SegmentSport sport;

  /// Newest first.
  final List<_Samples> tracks;

  /// Every sample has a global index: `offset[track] + i`.
  late final Int32List offset;
  late final Int32List trackOf;
  late final double cell;
  final Map<int, List<int>> grid = {};

  List<FrequentSegment> detect() {
    if (tracks.length < minEfforts) return const [];
    _index();
    final spans = [for (var a = 0; a < tracks.length; a++) _spans(a)];
    final used = Uint8List(trackOf.length);
    final member = List.filled(tracks.length, 0);
    final found = <FrequentSegment>[];

    while (found.length < maxSegmentsPerSport) {
      final best = _best(spans, used, member);
      if (best == null) break;
      final seed = tracks[best.seed];
      final end = best.start + best.samples;
      final supporters = <int>{best.seed};
      for (final s in spans[best.seed]) {
        if (member[s.other] < maxSegmentsPerActivity &&
            s.start <= best.start &&
            s.end >= end) {
          supporters.add(s.other);
        }
      }
      final length = best.samples * config.spacing;
      final efforts = <SegmentEffort>[];
      final members = <int>[];
      for (final b in supporters) {
        final pass = _fastestPass(seed, best.start, best.samples, tracks[b]);
        if (pass == null) continue;
        members.add(b);
        efforts.add(
          SegmentEffort(
            activityId: tracks[b].id,
            startSeconds: pass.startSeconds,
            seconds: pass.seconds,
          ),
        );
      }
      if (efforts.length < minEfforts) {
        // Not confirmed: never offer this seed's window again.
        used.fillRange(
          offset[best.seed] + best.start,
          offset[best.seed] + end + 1,
          1,
        );
        continue;
      }
      for (final b in members) {
        member[b]++;
      }
      // Block the road itself, in every track.
      for (var i = best.start; i <= end; i++) {
        _near(seed, i, (j, _, _) => used[j] = 1);
        used[offset[best.seed] + i] = 1;
      }
      efforts.sort((a, b) {
        final c = a.seconds.compareTo(b.seconds);
        return c != 0 ? c : a.activityId.compareTo(b.activityId);
      });
      found.add(
        FrequentSegment(
          sport: sport,
          length: length,
          points: [
            for (var i = best.start; i <= end; i++)
              RoutePoint(seed.lat[i], seed.lng[i]),
          ],
          efforts: efforts,
        ),
      );
    }

    final order = [for (var i = 0; i < found.length; i++) i]
      ..sort((a, b) {
        var c = found[b].efforts.length.compareTo(found[a].efforts.length);
        if (c == 0) c = found[b].length.compareTo(found[a].length);
        return c != 0 ? c : a.compareTo(b);
      });
    return [for (final i in order) found[i]];
  }

  void _index() {
    offset = Int32List(tracks.length);
    var total = 0;
    var minCos = 1.0;
    for (var a = 0; a < tracks.length; a++) {
      offset[a] = total;
      total += tracks[a].length;
      minCos = math.min(minCos, tracks[a].cosLat);
    }
    trackOf = Int32List(total);
    // Wide enough that the 3×3 cells around a sample cover the tolerance.
    cell = config.tolerance / minCos;
    for (var a = 0; a < tracks.length; a++) {
      final s = tracks[a];
      for (var i = 0; i < s.length; i++) {
        final g = offset[a] + i;
        trackOf[g] = a;
        final key =
            (s.x[i] / cell).floor() * _cellStride + (s.y[i] / cell).floor();
        (grid[key] ??= []).add(g);
      }
    }
  }

  /// Calls [visit] for every sample (of any track) within tolerance of
  /// sample [i] of [a] and heading the same way, with its squared Mercator
  /// distance.
  void _near(
    _Samples a,
    int i,
    void Function(int global, int track, double distSq) visit,
  ) {
    final x = a.x[i], y = a.y[i], hx = a.hx[i], hy = a.hy[i];
    final limit = config.tolerance / a.cosLat;
    final limitSq = limit * limit;
    final cx = (x / cell).floor(), cy = (y / cell).floor();
    for (var dx = -1; dx <= 1; dx++) {
      for (var dy = -1; dy <= 1; dy++) {
        final list = grid[(cx + dx) * _cellStride + cy + dy];
        if (list == null) continue;
        for (final g in list) {
          final b = trackOf[g];
          final s = tracks[b];
          final j = g - offset[b];
          final ex = s.x[j] - x, ey = s.y[j] - y;
          final d = ex * ex + ey * ey;
          if (d > limitSq) continue;
          if (s.hx[j] * hx + s.hy[j] * hy < minHeadingCos) continue;
          visit(g, b, d);
        }
      }
    }
  }

  /// The stretches of seed [a] each other track follows, ordered by track and
  /// start.
  List<_Span> _spans(int a) {
    final seed = tracks[a];
    final out = <_Span>[];
    final byTrack = List<List<_Chain>>.generate(tracks.length, (_) => []);
    final active = <_Chain>[];
    final minSamples = (config.lengths.first / config.spacing).floor();
    // Neighbouring samples of one pass, as opposed to another pass.
    final samePass = (2 * config.tolerance / config.spacing).ceil() + 1;

    void close(_Chain c) {
      if (c.aLast - c.aStart >= minSamples) {
        out.add(_Span(c.other, c.aStart, c.aLast));
      }
    }

    for (var i = 0; i < seed.length; i++) {
      _near(seed, i, (g, b, d) {
        if (b == a) return;
        final j = g - offset[b];
        for (final c in byTrack[b]) {
          if (c.pending >= 0 && (j - c.pending).abs() <= samePass) {
            if (d < c.pendingDist) {
              c.pending = j;
              c.pendingDist = d;
            }
            return;
          }
          if (c.aLast < 0) continue;
          final step = i - c.aLast;
          if (j >= c.bLast - 1 &&
              (j - c.bLast - step).abs() <= 2 + 0.5 * step) {
            if (c.pending < 0 || d < c.pendingDist) {
              c.pending = j;
              c.pendingDist = d;
            }
            return;
          }
        }
        final chain = _Chain(b, i, j, j, d);
        byTrack[b].add(chain);
        active.add(chain);
      });
      var kept = 0;
      for (final c in active) {
        if (c.pending >= 0) {
          c.bLast = c.pending;
          c.aLast = i;
          c.pending = -1;
        }
        if ((i - c.aLast) * config.spacing > config.maxGap) {
          close(c);
          byTrack[c.other].remove(c);
        } else {
          active[kept++] = c;
        }
      }
      active.length = kept;
    }
    active.forEach(close);
    out.sort((p, q) {
      final c = p.other.compareTo(q.other);
      return c != 0 ? c : p.start.compareTo(q.start);
    });
    return out;
  }

  /// The highest-scoring window left (efforts² × length); ties go to the
  /// longer, then to the oldest seed, so segments stay put as activities
  /// arrive.
  _Window? _best(List<List<_Span>> spans, Uint8List used, List<int> member) {
    _Window? best;
    for (var a = tracks.length - 1; a >= 0; a--) {
      if (member[a] >= maxSegmentsPerActivity) continue;
      final n = tracks[a].length;
      final usedSum = Int32List(n + 1);
      for (var i = 0; i < n; i++) {
        usedSum[i + 1] = usedSum[i] + used[offset[a] + i];
      }
      final diff = Int32List(n + 1);
      for (final length in config.lengths.reversed) {
        final k = (length / config.spacing).floor();
        if (k >= n) continue;
        diff.fillRange(0, n + 1, 0);
        // Overlapping start ranges of one track (laps) count once.
        var other = -1, from = 0, to = -1;
        void flush() {
          if (to < from) return;
          diff[from]++;
          diff[to + 1]--;
        }

        for (final s in spans[a]) {
          if (member[s.other] >= maxSegmentsPerActivity) continue;
          final last = s.end - k;
          if (last < s.start) continue;
          if (s.other == other && s.start <= to + 1) {
            to = math.max(to, last);
          } else {
            flush();
            other = s.other;
            from = s.start;
            to = last;
          }
        }
        flush();

        var count = 1;
        final maxUsed = (maxReuse * (k + 1)).floor();
        for (var start = 0; start + k < n; start++) {
          count += diff[start];
          if (count < minEfforts) continue;
          if (usedSum[start + k + 1] - usedSum[start] > maxUsed) continue;
          final samples = k;
          final score = (count * count * samples * config.spacing).round();
          if (best == null ||
              score > best.score ||
              (score == best.score && samples > best.samples)) {
            best = _Window(a, start, samples, score);
          }
        }
      }
    }
    return best;
  }

  /// [track]'s fastest pass over the [k] spacings of [seed] from [from], or
  /// null if it never covers them.
  _Pass? _fastestPass(_Samples seed, int from, int k, _Samples track) {
    final limit = config.tolerance / seed.cosLat;
    final limitSq = limit * limit;
    double distSq(int s, int j) {
      final dx = track.x[j] - seed.x[s], dy = track.y[j] - seed.y[s];
      return dx * dx + dy * dy;
    }

    // The nearest sample of each visit to seed sample [s].
    List<int> visits(int s) {
      final out = <int>[];
      var nearest = -1;
      var nearestDist = 0.0;
      for (var j = 0; j < track.length; j++) {
        final d = distSq(s, j);
        if (d <= limitSq &&
            track.hx[j] * seed.hx[s] + track.hy[j] * seed.hy[s] >=
                minHeadingCos) {
          if (nearest < 0 || d < nearestDist) {
            nearest = j;
            nearestDist = d;
          }
        } else if (nearest >= 0) {
          out.add(nearest);
          nearest = -1;
        }
      }
      if (nearest >= 0) out.add(nearest);
      return out;
    }

    // The elapsed time at the point of the track nearest seed sample [s],
    // around sample [j].
    double timeAt(int s, int j) {
      var bestDist = double.infinity;
      var time = track.t[j];
      for (var a = math.max(j - 1, 0); a <= j && a + 1 < track.length; a++) {
        final dx = track.x[a + 1] - track.x[a],
            dy = track.y[a + 1] - track.y[a];
        final len = dx * dx + dy * dy;
        final f = len == 0
            ? 0.0
            : (((seed.x[s] - track.x[a]) * dx + (seed.y[s] - track.y[a]) * dy) /
                      len)
                  .clamp(0.0, 1.0);
        final ex = track.x[a] + dx * f - seed.x[s];
        final ey = track.y[a] + dy * f - seed.y[s];
        final d = ex * ex + ey * ey;
        if (d < bestDist) {
          bestDist = d;
          time = track.t[a] + (track.t[a + 1] - track.t[a]) * f;
        }
      }
      return time;
    }

    final to = from + k;
    final ends = visits(to);
    if (ends.isEmpty) return null;
    final length = k * config.spacing;
    final slack = math.max(maxLengthError * length, 3 * config.spacing);
    final window = 3 + (0.1 * k).ceil();
    _Pass? best;
    for (final s0 in visits(from)) {
      int? e;
      for (final j in ends) {
        if (j <= s0) continue;
        if (e == null || (j - s0 - k).abs() < (e - s0 - k).abs()) e = j;
      }
      if (e == null || (e - s0 - k).abs() * config.spacing > slack) continue;
      var covered = 0;
      for (var i = 0; i <= k; i++) {
        final center = s0 + (i * (e - s0) / k).round();
        final last = math.min(center + window, track.length - 1);
        for (var j = math.max(center - window, 0); j <= last; j++) {
          if (distSq(from + i, j) <= limitSq) {
            covered++;
            break;
          }
        }
      }
      if (covered < minCoverage * (k + 1)) continue;
      final start = timeAt(from, s0);
      final seconds = timeAt(to, e) - start;
      if (seconds <= 0) continue;
      if (best == null || seconds < best.seconds) best = _Pass(start, seconds);
    }
    return best;
  }
}
