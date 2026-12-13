import '../data/models/local_activity.dart';

/// Concrete facts about one session set against the athlete's own recent
/// history (same sport), computed from the local cache only.
class SessionHighlights {
  const SessionHighlights({
    this.efficiency,
    this.efficiencyDeltaPercent,
    this.efficiencySamples = 0,
    this.efficiencyIsPower = false,
    this.restDays,
    this.weekSharePercent,
    this.weekLoad,
    this.longestRank,
    this.loadRank,
    this.rankPool = 0,
  });

  /// Efficiency factor: power (or speed in m/s ×100) per heart-beat rate.
  final double? efficiency;

  /// Against the median of similar sessions; `null` without enough of them.
  final double? efficiencyDeltaPercent;
  final int efficiencySamples;
  final bool efficiencyIsPower;

  /// Whole days since the previous session (any sport); `null` if none known.
  final int? restDays;

  /// This session's share of the Monday–Sunday week's load, and that load.
  final int? weekSharePercent;
  final int? weekLoad;

  /// 1-based rank by duration / load among the sport's sessions in the window.
  final int? longestRank;
  final int? loadRank;
  final int rankPool;

  bool get isEmpty =>
      efficiency == null &&
      restDays == null &&
      weekSharePercent == null &&
      longestRank == null &&
      loadRank == null;
}

num? _num(Map<String, dynamic> raw, String key) {
  final v = raw[key];
  return v is num ? v : null;
}

/// (value, isPower) — efficiency factor of [a], or `null` when it has no
/// heart rate or neither power nor speed.
({double value, bool power})? efficiencyOf(LocalActivity a) {
  final hr = _num(a.raw, 'average_heartrate');
  if (hr == null || hr < 60) return null;
  final np =
      _num(a.raw, 'icu_weighted_avg_watts') ?? _num(a.raw, 'icu_average_watts');
  if (np != null && np > 0) return (value: np / hr, power: true);
  final speed = _num(a.raw, 'average_speed');
  if (speed != null && speed > 0) {
    return (value: speed * 100 / hr, power: false);
  }
  return null;
}

String _sportKey(String? type) {
  final t = (type ?? '').toLowerCase();
  if (t.contains('swim')) return 'swim';
  if (t.contains('ride') || t.contains('bike')) return 'ride';
  if (t.contains('run')) return 'run';
  return t;
}

DateTime? _day(String iso) =>
    iso.length < 10 ? null : DateTime.tryParse(iso.substring(0, 10));

double _median(List<double> xs) {
  final s = [...xs]..sort();
  final m = s.length ~/ 2;
  return s.length.isOdd ? s[m] : (s[m - 1] + s[m]) / 2;
}

/// Builds the highlights for [activity] from [history] (every cached
/// activity in the look-back window, the session itself included or not).
SessionHighlights computeHighlights(
  LocalActivity activity,
  List<LocalActivity> history,
) {
  final others = [
    for (final h in history)
      if (h.id != activity.id) h,
  ];
  final day = _day(activity.date);
  final sport = _sportKey(activity.type);
  final sameSport = [
    for (final h in others)
      if (_sportKey(h.type) == sport) h,
  ];

  // Efficiency against up to the last 8 similar (±40 % duration) sessions
  // before this one.
  final mine = efficiencyOf(activity);
  double? delta;
  var samples = 0;
  if (mine != null) {
    final secs = activity.movingTime ?? 0;
    final peers = <double>[];
    final earlier = [
      for (final h in sameSport)
        if (h.date.compareTo(activity.date) <= 0) h,
    ]..sort((a, b) => b.date.compareTo(a.date));
    for (final h in earlier) {
      final e = efficiencyOf(h);
      final t = h.movingTime ?? 0;
      if (e == null || e.power != mine.power) continue;
      if (secs > 0 && (t < secs * 0.6 || t > secs * 1.4)) continue;
      peers.add(e.value);
      if (peers.length == 8) break;
    }
    samples = peers.length;
    if (samples >= 3) {
      final base = _median(peers);
      if (base > 0) delta = (mine.value - base) / base * 100;
    }
  }

  // Days since the previous session before this one.
  int? rest;
  if (day != null) {
    DateTime? prev;
    for (final h in others) {
      final d = _day(h.date);
      if (d == null || !d.isBefore(day)) continue;
      if (prev == null || d.isAfter(prev)) prev = d;
    }
    if (prev != null) rest = day.difference(prev).inDays - 1;
  }

  // Share of the week's load.
  int? share;
  int? weekLoad;
  final load = activity.trainingLoad;
  if (day != null && load != null && load > 0) {
    final monday = day.subtract(Duration(days: day.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    var total = load;
    for (final h in others) {
      final d = _day(h.date);
      if (d == null || d.isBefore(monday) || d.isAfter(sunday)) continue;
      total += h.trainingLoad ?? 0;
    }
    weekLoad = total;
    if (total > load) share = (load / total * 100).round();
  }

  // Ranks within the sport's window (needs a few to mean something).
  int? longest;
  int? loadRank;
  final pool = sameSport.length + 1;
  if (pool >= 5) {
    final secs = activity.movingTime;
    if (secs != null && secs > 0) {
      final longer = sameSport.where((h) => (h.movingTime ?? 0) > secs).length;
      longest = longer + 1;
    }
    if (load != null && load > 0) {
      loadRank =
          sameSport.where((h) => (h.trainingLoad ?? 0) > load).length + 1;
    }
  }

  return SessionHighlights(
    efficiency: mine?.value,
    efficiencyDeltaPercent: delta,
    efficiencySamples: samples,
    efficiencyIsPower: mine?.power ?? false,
    restDays: rest,
    weekSharePercent: share,
    weekLoad: weekLoad,
    longestRank: longest,
    loadRank: loadRank,
    rankPool: pool,
  );
}
