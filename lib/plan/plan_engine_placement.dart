part of 'plan_engine.dart';

/// Choosing the days of a week's sessions, adding strength, and writing a
/// template's steps.
extension _Placement on PlanEngine {
  /// Assigns a weekday to each entry of [slots] (same order), one session
  /// a day. The long session takes the last chosen day, the interval session
  /// the day furthest from it so hard days aren't back to back, Z2 the rest.
  List<int> _chooseDays(Set<int> available, List<SessionSlot> slots) {
    final sorted = available.toList()..sort();
    final n = slots.length;
    final chosen = <int>[];
    if (sorted.length <= n) {
      chosen.addAll(sorted);
    } else if (n == 1) {
      chosen.add(sorted.last);
    } else {
      for (var i = 0; i < n; i++) {
        chosen.add(sorted[(i * (sorted.length - 1) / (n - 1)).round()]);
      }
    }

    final longDay = chosen.last;
    final remaining = chosen.sublist(0, chosen.length - 1);
    final intervalDay = remaining.isEmpty
        ? null
        : (remaining.toList()..sort((a, b) {
                final byDistance = _distance(
                  b,
                  longDay,
                ).compareTo(_distance(a, longDay));
                return byDistance != 0 ? byDistance : a.compareTo(b);
              }))
              .first;

    final z2Days = remaining.where((d) => d != intervalDay).toList();
    final result = <int>[];
    for (final slot in slots) {
      switch (slot) {
        case SessionSlot.long:
          result.add(longDay);
        case SessionSlot.intervals:
          result.add(intervalDay ?? longDay);
        case SessionSlot.z2:
          result.add(z2Days.isNotEmpty ? z2Days.removeAt(0) : longDay);
        case SessionSlot.strength:
          // Strength is placed after the week is built (_withStrength).
          result.add(longDay);
      }
    }
    return result;
  }

  static int _distance(int a, int b) {
    final diff = (a - b).abs();
    return math.min(diff, 7 - diff);
  }

  /// Where each of [entries] goes, and which of the athlete's preferences
  /// the week couldn't honour (as [PlanWeek.notes] codes). A single-sport
  /// goal with no preferences keeps the original spread-out placement, so
  /// existing plans don't move; everything else is placed by cost.
  ({List<int>? days, List<String> notes}) _place(
    Goal goal,
    List<_Entry> entries,
  ) {
    final hasPreferences =
        goal.longDays.isNotEmpty ||
        goal.intervalDays.isNotEmpty ||
        goal.maxSessionsPerDay != null;
    if (!goal.isTriathlon && !hasPreferences) {
      return (
        days: _chooseDays(goal.weekdays, [for (final e in entries) e.slot]),
        notes: const [],
      );
    }
    final days = _placeByCost(goal, entries);
    if (days == null) return (days: null, notes: const []);

    final notes = <String>[];
    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      final wanted = goal.longDays[e.sport];
      if (e.slot == SessionSlot.long && wanted != null && days[i] != wanted) {
        notes.add('${PlanEngine.noteLongDay}:${e.sport}');
      }
    }
    final intervalIndexes = [
      for (var i = 0; i < entries.length; i++)
        if (entries[i].slot == SessionSlot.intervals) i,
    ];
    if (goal.intervalDays.isNotEmpty &&
        intervalIndexes.isNotEmpty &&
        !intervalIndexes.any((i) => goal.intervalDays.contains(days[i]))) {
      notes.add(PlanEngine.noteIntervalDay);
    }
    return (days: days, notes: notes);
  }

  /// [weeks] with the goal's strength & mobility sessions added, after the
  /// endurance sessions are placed (they never move for strength):
  ///
  /// * the dose follows the phase ([strengthDoseFor]): heavy in build weeks
  ///   (up to 2), maintenance (1) in the [strengthPeakWeeks] build weeks
  ///   before a taper, mobility (1) in recovery and taper weeks, none in
  ///   the race week;
  /// * only on training days, never on a day holding two sessions already,
  ///   never the day before an interval, long or openers session (across
  ///   week ends), never on a taper week's key-session day, and never on
  ///   consecutive days with another strength session;
  /// * preferred strength days first, then days with an easy session, then
  ///   free days, a long or interval day only as a last resort.
  ///
  /// Strength load is counted apart from the endurance load (see
  /// `strength.dart`), so the targets, the CTL projection and the 80/20
  /// share computed for [weeks] stay as they are.
  List<PlanWeek> _withStrength(Goal goal, List<PlanWeek> weeks) {
    if (goal.strengthPerWeek <= 0) return weeks;
    final hardDates = <DateTime>{
      for (final w in weeks)
        for (final s in w.sessions)
          if (s.slot == SessionSlot.intervals || s.slot == SessionSlot.long)
            s.date,
    };
    final firstTaper = weeks.indexWhere((w) => isTaperPhase(w.phase));
    final strengthDates = <DateTime>{};
    final result = <PlanWeek>[];
    for (final week in weeks) {
      final peak =
          firstTaper >= 0 &&
          week.index < firstTaper &&
          week.index >= firstTaper - strengthPeakWeeks &&
          week.phase == buildPhase;
      final dose = strengthDoseFor(
        week.phase,
        goal.strengthPerWeek,
        peak: peak,
      );
      if (dose == null) {
        result.add(week);
        continue;
      }
      final added = <PlanSession>[];
      for (var n = 0; n < dose.count; n++) {
        final day = _strengthDay(
          goal: goal,
          week: week,
          hardDates: hardDates,
          strengthDates: strengthDates,
        );
        if (day == null) break;
        strengthDates.add(day);
        final minutes = dose.minutes;
        added.add(
          PlanSession(
            weekIndex: week.index,
            date: day,
            slot: SessionSlot.strength,
            templateId: strengthTemplateId(dose.focus),
            name: strengthName(dose.focus),
            sport: strengthSport,
            minutes: minutes,
            load: dose.load,
            // Outside the 80/20 share; recorded as all easy for safety.
            lowMinutes: minutes.toDouble(),
            description: strengthDescription(dose.focus, variant: n),
          ),
        );
      }
      final sessions = [...week.sessions, ...added]
        ..sort((a, b) => a.date.compareTo(b.date));
      result.add(
        week.withSessions(
          sessions,
          notes: added.length < dose.count
              ? [...week.notes, PlanEngine.noteStrength]
              : null,
        ),
      );
    }
    return result;
  }

  /// The best day of [week] for one more strength session, or `null`.
  DateTime? _strengthDay({
    required Goal goal,
    required PlanWeek week,
    required Set<DateTime> hardDates,
    required Set<DateTime> strengthDates,
  }) {
    final taper = isTaperPhase(week.phase);
    DateTime? best;
    var bestCost = double.infinity;
    for (final weekday in goal.weekdays.toList()..sort()) {
      final day = PlanEngine._plusDays(week.startDate, weekday - 1);
      final there = week.sessions.where((s) => s.date == day).toList();
      if (there.length >= 2) continue;
      if (hardDates.contains(PlanEngine._plusDays(day, 1))) continue;
      if (strengthDates.contains(day) ||
          strengthDates.contains(PlanEngine._plusDays(day, -1)) ||
          strengthDates.contains(PlanEngine._plusDays(day, 1))) {
        continue;
      }
      final hardThere = hardDates.contains(day);
      if (taper && hardThere) continue;
      var cost = 0.0;
      if (goal.strengthDays.contains(weekday)) cost -= 100;
      if (hardThere) {
        cost += 50;
      } else if (there.isEmpty) {
        cost += 5;
      }
      // Two sessions in a week: spread them out.
      for (final other in strengthDates) {
        final gap = other.difference(day).inDays.abs();
        if (gap < 7) cost -= gap;
      }
      if (cost < bestCost) {
        bestCost = cost;
        best = day;
      }
    }
    return best;
  }

  /// Places [entries] in their order (long, intervals, Z2): at most the
  /// goal's sessions per day, long sessions on different days, a sport's
  /// intervals and long session never on one day, preferred days first,
  /// hard sessions spread out, one sport per day where possible. Greedy and
  /// deterministic; `null` when a session finds no day.
  List<int>? _placeByCost(Goal goal, List<_Entry> entries) {
    final days = goal.weekdays.toList()..sort();
    final perDay = goal.effectiveMaxPerDay;
    final placed = <int, List<_Entry>>{for (final d in days) d: []};
    final result = <int>[];
    for (final entry in entries) {
      int? best;
      var bestCost = double.infinity;
      for (final day in days) {
        final there = placed[day]!;
        if (there.length >= perDay) continue;
        if (entry.slot == SessionSlot.long &&
            there.any((e) => e.slot == SessionSlot.long)) {
          continue;
        }
        if (entry.isHard &&
            there.any((e) => e.sport == entry.sport && e.isHard)) {
          continue;
        }
        var cost = 10.0 * there.length;
        if (there.any((e) => e.sport == entry.sport)) cost += 1000;
        if (entry.slot == SessionSlot.long &&
            goal.longDays[entry.sport] == day) {
          cost -= 200;
        }
        if (entry.slot == SessionSlot.intervals &&
            goal.intervalDays.contains(day)) {
          cost -= 100;
        }
        if (entry.isHard) {
          cost += 50.0 * there.where((e) => e.isHard).length;
          for (final other in days) {
            if (other != day && _distance(other, day) == 1) {
              cost += 5.0 * placed[other]!.where((e) => e.isHard).length;
            }
          }
        }
        if (entry.slot == SessionSlot.long && day < DateTime.saturday) {
          cost += 3;
        }
        if (cost < bestCost) {
          bestCost = cost;
          best = day;
        }
      }
      if (best == null) return null;
      placed[best]!.add(entry);
      result.add(best);
    }
    return result;
  }

  /// Turns a template's structure into Intervals.icu step syntax for
  /// [targetMinutes], returning the text and the minutes it adds up to.
  ({String description, int minutes}) _renderSteps(
    List<StepSpec> steps,
    int targetMinutes,
    String sport, {
    String? techniqueDrill,
  }) {
    final suffix = sport == 'Run' || sport == 'Swim' ? ' Pace' : '';
    String pct(Intensity i) => '${i.forSport(sport).round()}%$suffix';

    final fixedMinutes = steps.whereType<FixedStep>().fold<int>(
      0,
      (sum, s) => sum + s.effort.minutes,
    );
    final hasFill = steps.any((s) => s is FillStep);

    // Repeats claim time first; a fill step takes what is left.
    var repeatCount = 0;
    final repeat = steps.whereType<RepeatStep>().firstOrNull;
    if (repeat != null) {
      final pair = repeat.work.minutes + repeat.rest.minutes;
      repeatCount = hasFill
          ? repeat.min
          : ((targetMinutes - fixedMinutes) / pair).floor().clamp(
              repeat.min,
              repeat.max,
            );
    }
    final repeatMinutes = repeat == null
        ? 0
        : repeatCount * (repeat.work.minutes + repeat.rest.minutes);
    final fillMinutes = hasFill
        ? math.max(5, targetMinutes - fixedMinutes - repeatMinutes)
        : 0;

    final lines = <String>[
      if (techniqueDrill != null) 'Technique focus: $techniqueDrill.',
    ];
    final drillSuffix = techniqueDrill == null ? '' : ' — $techniqueDrill';
    for (final step in steps) {
      switch (step) {
        case FixedStep():
          lines.add('- ${step.effort.minutes}m ${pct(step.effort.intensity)}');
        case FillStep():
          lines.add('- ${fillMinutes}m ${pct(step.intensity)}$drillSuffix');
        case RepeatStep():
          lines
            ..add('${repeatCount}x')
            ..add(
              '  - ${step.work.minutes}m '
              '${pct(step.work.intensity)}$drillSuffix',
            )
            ..add('  - ${step.rest.minutes}m ${pct(step.rest.intensity)}');
      }
    }
    return (
      description: lines.join('\n'),
      minutes: fixedMinutes + repeatMinutes + fillMinutes,
    );
  }
}
