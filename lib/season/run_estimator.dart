import 'dart:math' as math;

/// The 5 km / 10 km estimate: races count as what the athlete can do, hard
/// training only as a lower bound ("at least this fast, never only this
/// fast"), with a range and what the figure rests on. Pure.

/// Riegel's exponent when the athlete's own races say nothing.
const defaultRunExponent = 1.06;

/// What one piece of evidence is.
enum RunEvidenceKind { race, training, criticalSpeed, threshold }

enum EstimateConfidence { high, medium, low }

/// A race or a training split.
class RunEffort {
  const RunEffort({
    required this.metres,
    required this.seconds,
    this.date,
    this.activityId,
    this.name,
    this.isRace = false,
  });

  final double metres;
  final double seconds;
  final DateTime? date;
  final String? activityId;
  final String? name;
  final bool isRace;
}

/// One input as shown to the athlete.
class RunEvidence {
  const RunEvidence({
    required this.kind,
    required this.metres,
    required this.seconds,
    required this.equivalentSeconds,
    required this.used,
    this.date,
    this.name,
  });

  final RunEvidenceKind kind;
  final double metres;
  final double seconds;
  final DateTime? date;
  final String? name;

  /// The effort converted to the estimated distance.
  final double equivalentSeconds;
  final bool used;
}

/// How the method would have done on past races. [meanAbsError] and [bias]
/// are fractions; bias > 0 means predicted too slow.
class RunBacktest {
  const RunBacktest({
    required this.count,
    required this.meanAbsError,
    required this.bias,
  });

  final int count;
  final double meanAbsError;
  final double bias;
}

class RunEstimate {
  const RunEstimate({
    required this.seconds,
    required this.low,
    required this.high,
    required this.exponent,
    required this.confidence,
    required this.evidence,
    required this.likelySubmaximal,
    this.backtest,
  });

  final double seconds;
  final double low;
  final double high;
  final double exponent;
  final EstimateConfidence confidence;
  final List<RunEvidence> evidence;

  /// No recent race and the training splits look easier than the threshold
  /// or critical speed suggest.
  final bool likelySubmaximal;
  final RunBacktest? backtest;

  /// The same estimate with every time multiplied by [factor].
  RunEstimate scaled(double factor) => RunEstimate(
    seconds: seconds * factor,
    low: low * factor,
    high: high * factor,
    exponent: exponent,
    confidence: confidence,
    evidence: evidence,
    likelySubmaximal: likelySubmaximal,
    backtest: backtest,
  );
}

/// Riegel's formula: the time for [to] metres from [seconds] over [from].
double riegel(
  double seconds,
  double from,
  double to, [
  double k = defaultRunExponent,
]) => seconds * math.pow(to / from, k).toDouble();

const _day = Duration(days: 1);
const _undatedAge = 42;
const _maxAge = 365;

int _age(RunEffort e, DateTime today) {
  final d = e.date;
  if (d == null) return _undatedAge;
  return DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
}

bool _usable(RunEffort e, double metres, DateTime today) {
  if (e.metres <= 0 || e.seconds < 210 || e.seconds > 13800) return false;
  if ((math.log(metres / e.metres)).abs() > math.log(4)) return false;
  final age = _age(e, today);
  return age >= 0 && age <= _maxAge;
}

/// The athlete's own exponent from pairs of races, shrunk towards
/// [defaultRunExponent] while there are few pairs. Training splits are left
/// out on purpose: they would push it upwards.
double personalExponent(List<RunEffort> races) {
  final pts = [
    for (final r in races)
      if (r.metres >= 3000 && r.metres <= 21100 && r.seconds > 0) r,
  ]..sort((a, b) => a.metres.compareTo(b.metres));
  final ks = <double>[];
  for (var i = 0; i < pts.length; i++) {
    for (var j = i + 1; j < pts.length; j++) {
      final a = pts[i], b = pts[j];
      if (b.metres / a.metres < 1.8) continue;
      final da = a.date, db = b.date;
      if (da != null && db != null && da.difference(db).abs() > _day * 120) {
        continue;
      }
      ks.add(math.log(b.seconds / a.seconds) / math.log(b.metres / a.metres));
    }
  }
  if (ks.isEmpty) return defaultRunExponent;
  ks.sort();
  final n = ks.length;
  final median = n.isOdd ? ks[n ~/ 2] : (ks[n ~/ 2 - 1] + ks[n ~/ 2]) / 2;
  final k = defaultRunExponent + (median - defaultRunExponent) * n / (n + 2);
  return k.clamp(1.03, 1.12);
}

/// Weighted mean of the logs, i.e. a weighted geometric mean.
double _logMean(List<(double seconds, double weight)> parts) {
  var sum = 0.0, weight = 0.0;
  for (final (s, w) in parts) {
    sum += w * math.log(s);
    weight += w;
  }
  return math.exp(sum / weight);
}

/// The estimate for [metres] on [today], or null when nothing usable is known.
/// The weights, half-lives and range bases are judgement calls, not
/// published values (docs/okf.md).
RunEstimate? estimateRun({
  required double metres,
  required DateTime today,
  List<RunEffort> races = const [],
  List<RunEffort> efforts = const [],
  double? criticalSpeed,
  double? dPrime,
  double? thresholdSpeed,
  double? weeklyKm,
  RunBacktest? backtest,
}) {
  if (metres <= 0) return null;
  final recentRaces = [
    for (final r in races)
      if (_age(r, today) >= 0 && _age(r, today) <= _maxAge) r,
  ];
  final k = personalExponent(recentRaces);
  double equivalent(RunEffort e) => riegel(e.seconds, e.metres, metres, k);

  // Races, weighted by recency and closeness in distance.
  final usedRaces = [
    for (final r in recentRaces)
      if (_usable(r, metres, today)) r,
  ];
  double weightOf(RunEffort r) =>
      math.pow(0.5, _age(r, today) / 120).toDouble() *
      math.exp(-math.log(metres / r.metres).abs());
  final weighted = [for (final r in usedRaces) (equivalent(r), weightOf(r))];
  final raceSeconds = weighted.isEmpty ? null : _logMean(weighted);
  final raceWeight = weighted.isEmpty
      ? 0.0
      : weighted.map((e) => e.$2).reduce(math.max);
  final freshRace = usedRaces.any((r) => _age(r, today) <= 180);

  // Threshold pace read as one-hour pace.
  double? threshold;
  final v = thresholdSpeed;
  if (v != null && v >= 2 && v <= 6.5) {
    threshold = riegel(3600, v * 3600, metres, k);
  }

  double? critical;
  if ((metres - 5000).abs() <= 50 &&
      criticalSpeed != null &&
      dPrime != null &&
      criticalSpeed >= 2 &&
      criticalSpeed <= 6.5 &&
      dPrime >= 50 &&
      dPrime <= 400) {
    final s = (metres - dPrime) / criticalSpeed;
    if (s >= 8 * 60 && s <= 35 * 60) critical = s;
  }

  // Training: the fastest split, after dropping what looks like GPS noise.
  var training = [
    for (final e in efforts)
      if (!e.isRace && _usable(e, metres, today)) e,
  ];
  final references = [?raceSeconds, ?threshold];
  if (references.isNotEmpty) {
    final floor = 0.94 * references.reduce(math.min);
    training = [
      for (final e in training)
        if (equivalent(e) >= floor) e,
    ];
  }
  RunEffort? fastest(Iterable<RunEffort> list) {
    RunEffort? best;
    for (final e in list) {
      if (best == null || equivalent(e) < equivalent(best)) best = e;
    }
    return best;
  }

  final split =
      fastest(training.where((e) => _age(e, today) <= 90)) ?? fastest(training);
  final splitSeconds = split == null ? null : equivalent(split);

  final parts = <(double, double)>[];
  var useTraining = false, useThreshold = false, useCritical = false;
  var useRaces = false;
  if (freshRace) {
    useRaces = true;
    parts.add((raceSeconds!, raceWeight));
    if (splitSeconds != null && splitSeconds < raceSeconds) {
      useTraining = true;
      parts.add((splitSeconds, 0.5));
    }
  } else {
    if (splitSeconds != null) {
      useTraining = true;
      parts.add((splitSeconds, 0.5));
    }
    if (critical != null) {
      useCritical = true;
      parts.add((critical, 0.2));
    }
    if (threshold != null) {
      useThreshold = true;
      parts.add((threshold, 0.2));
    }
    if (raceSeconds != null) {
      useRaces = true;
      parts.add((raceSeconds, 0.5 * raceWeight));
    }
  }
  if (parts.isEmpty) return null;
  var seconds = _logMean(parts);

  // A recent real effort over the very distance proves at least that time.
  RunEffort? cap;
  for (final e in [...usedRaces, ...training]) {
    if ((e.metres - metres).abs() > metres * 0.01) continue;
    if (_age(e, today) > 42) continue;
    final scaled = e.seconds * metres / e.metres;
    if (scaled < seconds) {
      seconds = scaled;
      cap = e;
    }
  }

  final references2 = [?critical, ?threshold];
  final reference = references2.isEmpty ? null : references2.reduce(math.min);
  final likelySubmaximal =
      !freshRace &&
      splitSeconds != null &&
      reference != null &&
      splitSeconds > 1.03 * reference;

  // Range.
  double base;
  if (usedRaces.any(
    (r) => _age(r, today) <= 90 && (r.metres - metres).abs() <= metres * 0.1,
  )) {
    base = 0.020;
  } else if (usedRaces.any(
    (r) =>
        _age(r, today) <= 180 &&
        math.max(r.metres, metres) / math.min(r.metres, metres) <= 2.2,
  )) {
    base = 0.030;
  } else if (useRaces) {
    base = 0.045;
  } else if (useTraining) {
    final close = references2.any((r) => (splitSeconds! - r).abs() <= 0.03 * r);
    base = close ? 0.045 : 0.060;
  } else {
    base = 0.070;
  }
  final used = [
    if (useRaces) raceSeconds!,
    if (useTraining) splitSeconds!,
    if (useCritical) critical!,
    if (useThreshold) threshold!,
  ];
  final spread = math.log(used.reduce(math.max) / used.reduce(math.min)) / 2;
  var half = math.sqrt(base * base + spread * spread);
  if (metres >= 10000 && weeklyKm != null && weeklyKm < 20) half += 0.01;
  if (backtest != null && backtest.count >= 3) {
    half = math.max(half, 1.25 * backtest.meanAbsError);
  }
  half = half.clamp(0.02, 0.12);

  RunEvidence row(RunEffort e, RunEvidenceKind kind, bool used) => RunEvidence(
    kind: kind,
    metres: e.metres,
    seconds: e.seconds,
    date: e.date,
    name: e.name,
    equivalentSeconds: equivalent(e),
    used: used,
  );
  final byWeight = [...usedRaces]
    ..sort((a, b) => weightOf(b).compareTo(weightOf(a)));
  final evidence = <RunEvidence>[
    for (final r in byWeight) row(r, RunEvidenceKind.race, useRaces),
    if (split != null)
      row(
        split,
        RunEvidenceKind.training,
        useTraining || identical(split, cap),
      ),
    if (cap != null && !cap.isRace && !identical(cap, split))
      row(cap, RunEvidenceKind.training, true),
    if (critical != null)
      RunEvidence(
        kind: RunEvidenceKind.criticalSpeed,
        metres: metres,
        seconds: critical,
        equivalentSeconds: critical,
        used: useCritical,
      ),
    if (threshold != null)
      RunEvidence(
        kind: RunEvidenceKind.threshold,
        metres: v! * 3600,
        seconds: 3600,
        equivalentSeconds: threshold,
        used: useThreshold,
      ),
  ];

  return RunEstimate(
    seconds: seconds,
    low: seconds * (1 - half - (likelySubmaximal ? 0.03 : 0)),
    high: seconds * (1 + half),
    exponent: k,
    confidence: half <= 0.03
        ? EstimateConfidence.high
        : half <= 0.05
        ? EstimateConfidence.medium
        : EstimateConfidence.low,
    evidence: evidence,
    likelySubmaximal: likelySubmaximal,
    backtest: backtest,
  );
}

/// The method replayed on past 5 and 10 km races, each with only what was
/// known before that day. Critical speed and threshold are left out: their
/// past values aren't stored, and today's would leak the future.
RunBacktest? backtestRuns({
  required List<RunEffort> races,
  required List<RunEffort> efforts,
}) {
  var count = 0;
  var abs = 0.0, bias = 0.0;
  for (final race in races) {
    final date = race.date;
    if (date == null || race.seconds <= 0) continue;
    final standard = [
      5000.0,
      10000.0,
    ].any((d) => (race.metres - d).abs() <= d * 0.03);
    if (!standard) continue;
    bool before(RunEffort e) =>
        e.date != null &&
        DateTime(
          e.date!.year,
          e.date!.month,
          e.date!.day,
        ).isBefore(DateTime(date.year, date.month, date.day)) &&
        (race.activityId == null || e.activityId != race.activityId);
    final estimate = estimateRun(
      metres: race.metres,
      today: date,
      races: [
        for (final r in races)
          if (before(r)) r,
      ],
      efforts: [
        for (final e in efforts)
          if (before(e)) e,
      ],
    );
    if (estimate == null) continue;
    final error = (estimate.seconds - race.seconds) / race.seconds;
    count++;
    abs += error.abs();
    bias += error;
  }
  if (count == 0) return null;
  return RunBacktest(
    count: count,
    meanAbsError: abs / count,
    bias: bias / count,
  );
}
