import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'knowledge.dart';

/// What the athlete is training for. Persisted locally; the next plan
/// generation reads it.
class Goal {
  const Goal({
    required this.targetType,
    required this.weekdays,
    required this.weeklyHours,
    this.sport = 'Run',
    this.eventDate,
    this.baselineWeeklyLoad,
    this.maxWeeklyIncrease,
    this.maxCtlRamp,
    this.weeks,
    this.sportMix = defaultSportMix,
    this.loadFactors = const [],
    this.holdEvery4th = true,
    this.slotShares,
    this.longDays = const {},
    this.intervalDays = const {},
    this.maxSessionsPerDay,
    this.strengthPerWeek = 0,
    this.strengthDays = const {},
    this.brickEvery = 0,
    this.raceDistance,
    this.swimLevel,
    this.raceTaper = const {},
  });

  /// A `GoalProfile.id` from the knowledge, e.g. `long_distance`.
  final String targetType;

  /// Days available for training, Monday = 1 .. Sunday = 7.
  final Set<int> weekdays;

  /// The weekly time budget; a week is scaled down to fit it.
  final double weeklyHours;

  /// Intervals.icu activity type the sessions are written for.
  final String sport;

  final DateTime? eventDate;

  /// Weekly load to build from when there is too little history to derive
  /// one. Also overrides the derived baseline when set.
  final double? baselineWeeklyLoad;

  /// Per-athlete overrides of the knowledge's ramp limits.
  final double? maxWeeklyIncrease;
  final double? maxCtlRamp;

  /// Plan length chosen by the athlete; `null` means [planWeeks] decides.
  final int? weeks;

  /// Triathlon only: percentage of weekly load per Intervals.icu sport
  /// (`Swim`, `Ride`, `Run`), in 5% steps, summing to 100.
  final Map<String, int> sportMix;

  /// Per-week share of the proposed load the athlete set in the load graph,
  /// 0.80..1.20; weeks beyond the list are at 1.0.
  final List<double> loadFactors;

  /// Whether every 4th proposed week holds the previous week's load
  /// instead of ramping.
  final bool holdEvery4th;

  /// Share of each sport's weekly load per slot (`z2`, `intervals`,
  /// `long`), in %; `null` uses the goal type's template shares.
  final Map<String, int>? slotShares;

  /// Preferred weekday (1-7) for the long session, by Intervals.icu sport.
  final Map<String, int> longDays;

  /// Preferred weekdays for interval sessions.
  final Set<int> intervalDays;

  /// Most sessions on one day; `null` means 2 for triathlon, 1 otherwise.
  final int? maxSessionsPerDay;

  /// Strength & mobility sessions per week asked for, 0-2. Saved goals
  /// from before the option load as 0, so their plans don't change; the
  /// goal editor starts a new goal at [defaultStrengthPerWeek].
  final int strengthPerWeek;

  /// Preferred weekdays (1-7) for strength sessions; training days only.
  final Set<int> strengthDays;

  /// Triathlon only: a run off the long ride every this many build weeks;
  /// 0 is none.
  final int brickEvery;

  /// The triathlon distance the bricks are dosed for (`sprint`, `olympic`,
  /// `half70`, `full140`); null keeps the fixed 20 minutes of goals saved
  /// before the choice existed.
  final String? raceDistance;

  /// Triathlon only: `advanced` or `specialist` technique sets; null is the
  /// standard one-drill session.
  final String? swimLevel;

  static const swimLevels = ['advanced', 'specialist'];

  /// Brick rhythm a new triathlon goal starts with.
  static const defaultBrickEvery = 2;

  static const raceDistances = ['sprint', 'olympic', 'half70', 'full140'];

  static String defaultRaceDistance(String targetType) =>
      targetType == 'short_event' ? 'olympic' : 'half70';

  /// Taper days the athlete chose for a race, by its ISO date; races not
  /// listed use their priority's taper.
  final Map<String, int> raceTaper;

  static const maxStrengthPerWeek = 2;
  static const defaultStrengthPerWeek = 1;

  static const slotKeys = ['z2', 'intervals', 'long'];

  int get effectiveMaxPerDay => maxSessionsPerDay ?? (isTriathlon ? 2 : 1);

  /// The sports a long-session day can be set for.
  List<String> get longDaySports =>
      isTriathlon ? const ['Ride', 'Run'] : [sport];

  /// This goal with preferences for days that are no longer training days
  /// (or sports no longer planned) dropped.
  Goal withoutStalePreferences() => copyWith(
    longDays: {
      for (final e in longDays.entries)
        if (weekdays.contains(e.value) && longDaySports.contains(e.key))
          e.key: e.value,
    },
    intervalDays: intervalDays.where(weekdays.contains).toSet(),
    strengthDays: strengthDays.where(weekdays.contains).toSet(),
  );

  static const triathlon = 'Triathlon';
  static const sports = ['Run', 'Ride', triathlon];
  static const triathlonSports = ['Swim', 'Ride', 'Run'];
  static const defaultSportMix = {'Swim': 15, 'Ride': 50, 'Run': 35};

  static const minWeeks = 2;
  static const maxWeeks = 16;
  static const defaultWeeks = 8;
  static const minFactor = 0.8;
  static const maxFactor = 1.2;
  static const factorStep = 0.05;

  bool get isTriathlon => sport == triathlon;

  /// The share of weekly load per Intervals.icu sport, 0..1. A single-sport
  /// goal is that sport at 100%; sports at 0% are left out.
  Map<String, double> get sportShares => isTriathlon
      ? {
          for (final s in triathlonSports)
            if ((sportMix[s] ?? 0) > 0) s: sportMix[s]! / 100,
        }
      : {sport: 1.0};

  /// The Monday a new block starts on: next Monday, or [today] when it is
  /// a Monday (a plan made on Monday starts that day).
  static DateTime defaultStart(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return day.weekday == DateTime.monday
        ? day
        : day.add(Duration(days: 8 - day.weekday));
  }

  /// The weeks from [startMonday] up to and including the one holding the
  /// event — the event week is the plan's last; `null` without an event.
  /// Zero or less when the event is before the block starts.
  int? weeksToEvent(DateTime startMonday) {
    final event = eventDate;
    if (event == null) return null;
    // UTC so a clock change in between doesn't eat a day.
    final days = DateTime.utc(event.year, event.month, event.day)
        .difference(
          DateTime.utc(startMonday.year, startMonday.month, startMonday.day),
        )
        .inDays;
    return days < 0 ? 0 : days ~/ 7 + 1;
  }

  /// The plan length for a block starting on [startMonday]: the athlete's
  /// choice, else the weeks up to and including the event week (at most
  /// [maxWeeks]), else [defaultWeeks].
  int planWeeks(DateTime startMonday) {
    final chosen = weeks;
    if (chosen != null) return chosen;
    final toEvent = weeksToEvent(startMonday);
    if (toEvent != null && toEvent >= minWeeks) {
      return toEvent > maxWeeks ? maxWeeks : toEvent;
    }
    return defaultWeeks;
  }

  /// Whether a block from [startMonday] ends in the event week — the only
  /// case it tapers.
  bool endsAtEvent(DateTime startMonday) {
    final toEvent = weeksToEvent(startMonday);
    return toEvent != null &&
        toEvent >= minWeeks &&
        planWeeks(startMonday) == toEvent;
  }

  /// The event is further away than one block can reach, so this block
  /// builds without a taper.
  bool eventBeyondPlan(DateTime startMonday) =>
      weeks == null && (weeksToEvent(startMonday) ?? 0) > maxWeeks;

  /// The load-graph factor for week [index].
  double factorFor(int index) =>
      index < loadFactors.length ? loadFactors[index] : 1.0;

  /// [loadFactors] trimmed or padded to [count] weeks.
  List<double> factorsFor(int count) => [
    for (var i = 0; i < count; i++) factorFor(i),
  ];

  /// Why this goal can't be used, or `null` when it can. [today] is the
  /// reference for "event date in the past"; [start] (default: the next
  /// block's Monday) for how many weeks fit before the event.
  String? validate({required DateTime today, DateTime? start}) {
    if (weekdays.length < 3) return 'Pick at least three training days.';
    if (weeklyHours <= 0) return 'Weekly hours must be above zero.';
    if (!sports.contains(sport)) return 'Unsupported sport "$sport".';
    final chosen = weeks;
    if (chosen != null && (chosen < minWeeks || chosen > maxWeeks)) {
      return 'A plan has $minWeeks to $maxWeeks weeks.';
    }
    if (isTriathlon) {
      final total = triathlonSports.fold<int>(
        0,
        (sum, s) => sum + (sportMix[s] ?? 0),
      );
      if (total != 100) return 'The sport mix adds up to $total%, not 100%.';
      final bad = sportMix.entries.where(
        (e) =>
            !triathlonSports.contains(e.key) || e.value < 0 || e.value % 5 != 0,
      );
      if (bad.isNotEmpty) return 'Sport shares are 0-100% in 5% steps.';
    }
    for (final f in loadFactors) {
      if (f < minFactor - 1e-9 || f > maxFactor + 1e-9) {
        return 'Week load is 80% to 120% of the proposal.';
      }
    }
    final shares = slotShares;
    if (shares != null) {
      final total = slotKeys.fold<int>(0, (sum, k) => sum + (shares[k] ?? 0));
      if (total != 100) {
        return 'The session mix adds up to $total%, not 100%.';
      }
      if (shares.entries.any(
        (e) => !slotKeys.contains(e.key) || e.value < 0 || e.value % 5 != 0,
      )) {
        return 'Session shares are 0-100% in 5% steps.';
      }
    }
    for (final e in longDays.entries) {
      if (!weekdays.contains(e.value)) {
        return 'The long-session day must be a training day.';
      }
    }
    final longRide = longDays['Ride'];
    if (isTriathlon && longRide != null && longRide == longDays['Run']) {
      return 'The long ride and long run need different days.';
    }
    if (!weekdays.containsAll(intervalDays)) {
      return 'Interval days must be training days.';
    }
    final perDay = maxSessionsPerDay;
    if (perDay != null && perDay != 1 && perDay != 2) {
      return 'At most 1 or 2 sessions a day.';
    }
    final distance = raceDistance;
    if (distance != null && !raceDistances.contains(distance)) {
      return 'Unknown race distance "$distance".';
    }
    final level = swimLevel;
    if (level != null && !swimLevels.contains(level)) {
      return 'Unknown swim technique level "$level".';
    }
    if (strengthPerWeek < 0 || strengthPerWeek > maxStrengthPerWeek) {
      return 'Strength & mobility is 0 to $maxStrengthPerWeek sessions a '
          'week.';
    }
    if (!weekdays.containsAll(strengthDays)) {
      return 'Strength days must be training days.';
    }
    final event = eventDate;
    if (event != null &&
        DateTime(
          event.year,
          event.month,
          event.day,
        ).isBefore(DateTime(today.year, today.month, today.day))) {
      return 'The event date is in the past.';
    }
    final toEvent = weeksToEvent(start ?? defaultStart(today));
    if (toEvent != null && toEvent < minWeeks) {
      return 'The event is too close for a new plan '
          '(it needs at least $minWeeks weeks).';
    }
    if (toEvent != null && chosen != null && chosen > toEvent) {
      return 'The plan can be at most $toEvent weeks: '
          'the event is in week $toEvent.';
    }
    return null;
  }

  Goal copyWith({
    String? targetType,
    Set<int>? weekdays,
    double? weeklyHours,
    String? sport,
    DateTime? eventDate,
    bool clearEventDate = false,
    double? baselineWeeklyLoad,
    double? maxWeeklyIncrease,
    double? maxCtlRamp,
    int? weeks,
    bool clearWeeks = false,
    Map<String, int>? sportMix,
    List<double>? loadFactors,
    bool? holdEvery4th,
    Map<String, int>? slotShares,
    bool clearSlotShares = false,
    Map<String, int>? longDays,
    Set<int>? intervalDays,
    int? maxSessionsPerDay,
    bool clearMaxSessionsPerDay = false,
    int? strengthPerWeek,
    Set<int>? strengthDays,
    int? brickEvery,
    String? raceDistance,
    bool clearRaceDistance = false,
    String? swimLevel,
    bool clearSwimLevel = false,
    Map<String, int>? raceTaper,
  }) => Goal(
    targetType: targetType ?? this.targetType,
    weekdays: weekdays ?? this.weekdays,
    weeklyHours: weeklyHours ?? this.weeklyHours,
    sport: sport ?? this.sport,
    eventDate: clearEventDate ? null : eventDate ?? this.eventDate,
    baselineWeeklyLoad: baselineWeeklyLoad ?? this.baselineWeeklyLoad,
    maxWeeklyIncrease: maxWeeklyIncrease ?? this.maxWeeklyIncrease,
    maxCtlRamp: maxCtlRamp ?? this.maxCtlRamp,
    weeks: clearWeeks ? null : weeks ?? this.weeks,
    sportMix: sportMix ?? this.sportMix,
    loadFactors: loadFactors ?? this.loadFactors,
    holdEvery4th: holdEvery4th ?? this.holdEvery4th,
    slotShares: clearSlotShares ? null : slotShares ?? this.slotShares,
    longDays: longDays ?? this.longDays,
    intervalDays: intervalDays ?? this.intervalDays,
    maxSessionsPerDay: clearMaxSessionsPerDay
        ? null
        : maxSessionsPerDay ?? this.maxSessionsPerDay,
    strengthPerWeek: strengthPerWeek ?? this.strengthPerWeek,
    strengthDays: strengthDays ?? this.strengthDays,
    brickEvery: brickEvery ?? this.brickEvery,
    raceDistance: clearRaceDistance ? null : raceDistance ?? this.raceDistance,
    swimLevel: clearSwimLevel ? null : swimLevel ?? this.swimLevel,
    raceTaper: raceTaper ?? this.raceTaper,
  );

  Map<String, dynamic> toJson() => {
    'brickEvery': brickEvery,
    'raceDistance': raceDistance,
    'swimLevel': swimLevel,
    'raceTaper': raceTaper,
    'targetType': targetType,
    'weekdays': weekdays.toList()..sort(),
    'weeklyHours': weeklyHours,
    'sport': sport,
    'eventDate': eventDate?.toIso8601String(),
    'baselineWeeklyLoad': baselineWeeklyLoad,
    'maxWeeklyIncrease': maxWeeklyIncrease,
    'maxCtlRamp': maxCtlRamp,
    'weeks': weeks,
    'sportMix': sportMix,
    'loadFactors': loadFactors,
    'holdEvery4th': holdEvery4th,
    'slotShares': slotShares,
    'longDays': longDays,
    'intervalDays': intervalDays.toList()..sort(),
    'maxSessionsPerDay': maxSessionsPerDay,
    'strengthPerWeek': strengthPerWeek,
    'strengthDays': strengthDays.toList()..sort(),
  };

  factory Goal.fromJson(Map<String, dynamic> json) => Goal(
    brickEvery: (json['brickEvery'] as num?)?.toInt() ?? 0,
    raceDistance: json['raceDistance'] as String?,
    swimLevel: json['swimLevel'] as String?,
    raceTaper: {
      for (final e
          in (json['raceTaper'] as Map<String, dynamic>? ?? const {}).entries)
        e.key: (e.value as num).toInt(),
    },
    targetType: json['targetType'] as String,
    weekdays: {for (final d in json['weekdays'] as List) (d as num).toInt()},
    weeklyHours: (json['weeklyHours'] as num).toDouble(),
    sport: json['sport'] as String? ?? 'Run',
    eventDate: json['eventDate'] == null
        ? null
        : DateTime.parse(json['eventDate'] as String),
    baselineWeeklyLoad: (json['baselineWeeklyLoad'] as num?)?.toDouble(),
    maxWeeklyIncrease: (json['maxWeeklyIncrease'] as num?)?.toDouble(),
    maxCtlRamp: (json['maxCtlRamp'] as num?)?.toDouble(),
    weeks: (json['weeks'] as num?)?.toInt(),
    sportMix: json['sportMix'] == null
        ? defaultSportMix
        : {
            for (final e in (json['sportMix'] as Map<String, dynamic>).entries)
              e.key: (e.value as num).toInt(),
          },
    loadFactors: [
      for (final f in json['loadFactors'] as List? ?? const [])
        (f as num).toDouble(),
    ],
    holdEvery4th: json['holdEvery4th'] as bool? ?? true,
    slotShares: json['slotShares'] == null
        ? null
        : {
            for (final e
                in (json['slotShares'] as Map<String, dynamic>).entries)
              e.key: (e.value as num).toInt(),
          },
    longDays: {
      for (final e
          in (json['longDays'] as Map<String, dynamic>? ?? const {}).entries)
        e.key: (e.value as num).toInt(),
    },
    intervalDays: {
      for (final d in json['intervalDays'] as List? ?? const [])
        (d as num).toInt(),
    },
    maxSessionsPerDay: (json['maxSessionsPerDay'] as num?)?.toInt(),
    // Absent in goals saved before strength & mobility existed: none, so a
    // saved goal's plan stays as it was.
    strengthPerWeek: (json['strengthPerWeek'] as num?)?.toInt() ?? 0,
    strengthDays: {
      for (final d in json['strengthDays'] as List? ?? const [])
        (d as num).toInt(),
    },
  );
}

/// Persists the single [Goal] in shared preferences — nothing secret, same
/// shape as the app's other settings.
class GoalStore {
  GoalStore();

  static const _key = 'plan.goal';

  Future<Goal?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      return Goal.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (error) {
      debugPrint('GoalStore: cannot read goal: $error');
      return null;
    }
  }

  Future<void> save(Goal goal) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(goal.toJson()));
  }
}

/// A limit on weekly load: what held a proposed week down, or what an
/// athlete-set week goes beyond.
enum WeekLimit { none, weeklyIncrease, ctlRamp, hours }

/// One session slot of a generated plan.
class PlanSession {
  PlanSession({
    this.id,
    required this.weekIndex,
    required this.date,
    required this.slot,
    required this.templateId,
    required this.name,
    required this.sport,
    required this.minutes,
    required this.load,
    required this.lowMinutes,
    required this.description,
    String? shortDescription,
    this.techniqueFocus = false,
    this.intervalsEventId,
    this.calendarEventId,
    this.status = PlanSessionStatus.planned,
  }) : shortDescription = (shortDescription == null || shortDescription.isEmpty)
           ? '$name · ${minutes}min'
           : shortDescription;

  final int? id;
  final int weekIndex;
  final DateTime date;
  final SessionSlot slot;
  final String templateId;
  final String name;
  final String sport;
  final int minutes;

  /// Estimated TSS for the session as built.
  final int load;

  /// Minutes of [minutes] at low intensity (the 80/20 numerator).
  final double lowMinutes;

  /// The workout in Intervals.icu step syntax — the full, detailed set
  /// information. Sent to Intervals.icu as-is and shown in the session
  /// detail sheet.
  final String description;

  /// A one-line summary shown wherever only the name fits (week grid,
  /// Calendar day view) — always set, falling back to a derived line
  /// (`"<name> · <minutes>min"`) when no richer content was generated.
  final String shortDescription;

  /// Whether the plan engine deterministically chose this swim session to
  /// be about technique (drills) rather than plain aerobic/threshold effort.
  final bool techniqueFocus;

  final String? intervalsEventId;
  final String? calendarEventId;
  final PlanSessionStatus status;

  /// A strength & mobility session — counted apart from the endurance load.
  bool get isStrength => slot == SessionSlot.strength;

  PlanSession copyWith({
    int? id,
    String? description,
    String? shortDescription,
    String? name,
    DateTime? date,
    String? intervalsEventId,
    String? calendarEventId,
    PlanSessionStatus? status,
  }) => PlanSession(
    id: id ?? this.id,
    weekIndex: weekIndex,
    date: date ?? this.date,
    slot: slot,
    templateId: templateId,
    name: name ?? this.name,
    sport: sport,
    minutes: minutes,
    load: load,
    lowMinutes: lowMinutes,
    description: description ?? this.description,
    shortDescription: shortDescription ?? this.shortDescription,
    techniqueFocus: techniqueFocus,
    intervalsEventId: intervalsEventId ?? this.intervalsEventId,
    calendarEventId: calendarEventId ?? this.calendarEventId,
    status: status ?? this.status,
  );
}

enum PlanSessionStatus { planned, created, failed }

/// One week of a plan: its phase, targets, sessions and 80/20 result.
class PlanWeek {
  const PlanWeek({
    required this.index,
    required this.phase,
    required this.startDate,
    required this.targetLoad,
    required this.requestedLoad,
    required this.limit,
    required this.projectedCtlEnd,
    required this.sessions,
    required this.lowIntensityTarget,
    required this.lowIntensityTolerance,
    this.factor = 1.0,
    this.warnings = const {},
    this.notes = const [],
  });

  final int index;
  final String phase;
  final DateTime startDate;

  /// The load the week is built for: the proposal times [factor].
  final double targetLoad;

  /// The proposed load for the week (the load curve's 100%).
  final double requestedLoad;

  /// What held the proposal down, if anything.
  final WeekLimit limit;

  /// The athlete's adjustment in the load graph, 0.80..1.20.
  final double factor;

  /// Limits the athlete-set [targetLoad] goes beyond. Shown, not enforced.
  final Set<WeekLimit> warnings;

  /// Preferences this week couldn't honour, as `PlanEngine` note codes
  /// (`longDay:<sport>`, `intervalDay`).
  final List<String> notes;

  /// Planned endurance load per Intervals.icu sport (strength excluded).
  Map<String, int> get loadBySport {
    final result = <String, int>{};
    for (final s in enduranceSessions) {
      result[s.sport] = (result[s.sport] ?? 0) + s.load;
    }
    return result;
  }

  /// CTL at the end of the week if the plan is followed; `null` without a
  /// current CTL to start from.
  final double? projectedCtlEnd;
  final List<PlanSession> sessions;
  final double lowIntensityTarget;
  final double lowIntensityTolerance;

  /// The swim/bike/run sessions: what the load target, planned load,
  /// minutes and the 80/20 share are about.
  Iterable<PlanSession> get enduranceSessions =>
      sessions.where((s) => !s.isStrength);

  /// Strength & mobility sessions, counted separately (see `strength.dart`).
  Iterable<PlanSession> get strengthSessions =>
      sessions.where((s) => s.isStrength);

  int get strengthMinutes =>
      strengthSessions.fold(0, (sum, s) => sum + s.minutes);
  int get strengthLoad => strengthSessions.fold(0, (sum, s) => sum + s.load);

  /// Endurance minutes (strength excluded).
  int get totalMinutes =>
      enduranceSessions.fold(0, (sum, s) => sum + s.minutes);

  /// Endurance load (strength excluded) — compared with [targetLoad].
  int get plannedLoad => enduranceSessions.fold(0, (sum, s) => sum + s.load);

  /// Share of planned endurance time at low intensity, 0..1; `null` for an
  /// empty week.
  double? get lowShare {
    if (totalMinutes == 0) return null;
    final low = enduranceSessions.fold<double>(
      0,
      (sum, s) => sum + s.lowMinutes,
    );
    return low / totalMinutes;
  }

  /// Flagged when the week has less easy time than the 80/20 target allows.
  /// More easy time than the target is not a problem.
  bool get outsideTolerance {
    final share = lowShare;
    return share != null && share < lowIntensityTarget - lowIntensityTolerance;
  }

  PlanWeek withSessions(List<PlanSession> sessions, {List<String>? notes}) =>
      PlanWeek(
        index: index,
        phase: phase,
        startDate: startDate,
        targetLoad: targetLoad,
        requestedLoad: requestedLoad,
        limit: limit,
        projectedCtlEnd: projectedCtlEnd,
        sessions: sessions,
        lowIntensityTarget: lowIntensityTarget,
        lowIntensityTolerance: lowIntensityTolerance,
        factor: factor,
        warnings: warnings,
        notes: notes ?? this.notes,
      );

  /// The week's figures after easing it around a race.
  PlanWeek withRaces({
    double? targetLoad,
    double? projectedCtlEnd,
    List<String>? notes,
  }) => PlanWeek(
    index: index,
    phase: phase,
    startDate: startDate,
    targetLoad: targetLoad ?? this.targetLoad,
    requestedLoad: requestedLoad,
    limit: limit,
    projectedCtlEnd: projectedCtlEnd ?? this.projectedCtlEnd,
    sessions: sessions,
    lowIntensityTarget: lowIntensityTarget,
    lowIntensityTolerance: lowIntensityTolerance,
    factor: factor,
    warnings: warnings,
    notes: notes ?? this.notes,
  );
}

/// A generated block of plan weeks.
class TrainingPlan {
  const TrainingPlan({
    this.id,
    required this.goalType,
    required this.sport,
    required this.startDate,
    required this.baselineLoad,
    required this.weeks,
    this.status = PlanStatus.draft,
    this.sportMix = const {},
  });

  final int? id;
  final String goalType;

  /// `Run`, `Ride` or `Triathlon`; sessions carry their own sport.
  final String sport;

  /// The triathlon mix the plan was built with; empty for one sport.
  final Map<String, int> sportMix;

  /// The Monday the block starts on.
  final DateTime startDate;
  final double baselineLoad;
  final List<PlanWeek> weeks;
  final PlanStatus status;

  Iterable<PlanSession> get sessions => weeks.expand((w) => w.sessions);

  TrainingPlan copyWith({int? id, PlanStatus? status, List<PlanWeek>? weeks}) =>
      TrainingPlan(
        id: id ?? this.id,
        goalType: goalType,
        sport: sport,
        startDate: startDate,
        baselineLoad: baselineLoad,
        weeks: weeks ?? this.weeks,
        status: status ?? this.status,
        sportMix: sportMix,
      );
}

enum PlanStatus { draft, active, removed }

/// Why no plan was generated.
enum PlanFailureKind {
  needsBaseline,
  invalidGoal,
  missingTemplate,
  notEnoughDays,
}

class PlanFailure {
  const PlanFailure(this.kind, this.message);

  final PlanFailureKind kind;
  final String message;
}

/// Either a plan or the reason there isn't one.
class PlanResult {
  const PlanResult.plan(TrainingPlan this.plan) : failure = null;
  const PlanResult.failure(PlanFailure this.failure) : plan = null;

  final TrainingPlan? plan;
  final PlanFailure? failure;
}
