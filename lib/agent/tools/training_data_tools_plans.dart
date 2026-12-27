part of 'training_data_tools.dart';

/// The plan, sync, adjustment and readiness tools.
extension _PlanToolHandlers on TrainingDataTools {
  Future<Map<String, dynamic>> _generatePlan(Map<String, dynamic> args) async {
    final knowledge = await _knowledge.load();
    final saved = await _goalStore.load();

    final goalType = (args['goal_type'] as String?) ?? saved?.targetType;
    final weekdays = (args['weekdays'] as List?)
        ?.map((d) => (d as num).toInt())
        .toSet();
    final hours = (args['weekly_hours'] as num?)?.toDouble();
    if (goalType == null ||
        (weekdays ?? saved?.weekdays) == null ||
        (hours ?? saved?.weeklyHours) == null) {
      return {
        'error':
            'No saved goal and not enough arguments. Ask the athlete for '
            'goal_type, weekdays and weekly_hours, then call again.',
        'known_goals': knowledge.goals.keys.toList(),
      };
    }
    final weeksArg = args['weeks'];
    if (weeksArg != null && weeksArg is! num) {
      return {'error': 'weeks must be a whole number from 2 to 16.'};
    }
    Map<String, int>? mix;
    final mixArg = args['sport_mix'];
    if (mixArg != null) {
      if (mixArg is! Map ||
          mixArg.values.any((v) => v is! num) ||
          mixArg.keys.any((k) => !Goal.triathlonSports.contains(k))) {
        return {
          'error':
              'sport_mix must map Swim, Ride and Run to whole percentages, '
              'e.g. {"Swim": 15, "Ride": 50, "Run": 35}.',
        };
      }
      mix = {
        for (final s in Goal.triathlonSports)
          s: ((mixArg[s] as num?) ?? 0).toInt(),
      };
    }
    List<double>? factors;
    final factorsArg = args['load_factors'];
    if (factorsArg != null) {
      if (factorsArg is! List || factorsArg.any((f) => f is! num)) {
        return {
          'error':
              'load_factors must be a list of numbers, one per week, each '
              '0.8 to 1.2 (share of the proposed load).',
        };
      }
      factors = [for (final f in factorsArg) (f as num).toDouble()];
    }
    final strengthArg = args['strength_per_week'];
    if (strengthArg != null &&
        (strengthArg is! num ||
            strengthArg < 0 ||
            strengthArg > Goal.maxStrengthPerWeek)) {
      return {
        'error': 'strength_per_week must be 0 to ${Goal.maxStrengthPerWeek}.',
      };
    }

    final brickArg = args['brick_every'];
    if (brickArg != null &&
        (brickArg is! num || !const [0, 1, 2].contains(brickArg))) {
      return {
        'error':
            'brick_every must be 0 (none), 1 (weekly) or 2 (every 2nd week).',
      };
    }
    final distanceArg = args['race_distance'];
    if (distanceArg != null && !Goal.raceDistances.contains(distanceArg)) {
      return {
        'error':
            'race_distance must be one of ${Goal.raceDistances.join(', ')}.',
      };
    }

    final sport = (args['sport'] as String?) ?? saved?.sport ?? 'Run';
    final triathlon = sport == Goal.triathlon;
    final brickEvery = (brickArg as num?)?.toInt();
    final strength = (strengthArg as num?)?.toInt();
    // A saved goal that becomes a triathlon has no brick choice yet.
    final toTriathlon = triathlon && saved != null && !saved.isTriathlon;
    // A saved goal keeps everything that isn't passed (preferences included);
    // a fresh triathlon goal starts with bricks like the goal editor's.
    final goal =
        (saved?.copyWith(
                  targetType: goalType,
                  weekdays: weekdays,
                  weeklyHours: hours,
                  sport: sport,
                  baselineWeeklyLoad: (args['baseline_weekly_load'] as num?)
                      ?.toDouble(),
                  weeks: (weeksArg as num?)?.toInt(),
                  sportMix: mix,
                  loadFactors: factors,
                  strengthPerWeek: strength,
                  brickEvery:
                      brickEvery ??
                      (toTriathlon ? Goal.defaultBrickEvery : null),
                  raceDistance:
                      distanceArg as String? ??
                      (toTriathlon ? Goal.defaultRaceDistance(goalType) : null),
                ) ??
                Goal(
                  targetType: goalType,
                  weekdays: weekdays!,
                  weeklyHours: hours!,
                  sport: sport,
                  baselineWeeklyLoad: (args['baseline_weekly_load'] as num?)
                      ?.toDouble(),
                  weeks: (weeksArg as num?)?.toInt(),
                  sportMix: mix ?? Goal.defaultSportMix,
                  loadFactors: factors ?? const [],
                  strengthPerWeek: strength ?? 0,
                  brickEvery:
                      brickEvery ?? (triathlon ? Goal.defaultBrickEvery : 0),
                  raceDistance:
                      distanceArg as String? ??
                      (triathlon ? Goal.defaultRaceDistance(goalType) : null),
                ))
            .withoutStalePreferences();

    final now = _clock();
    final requested = TrainingDataTools._parseDate(args['start_date']);
    final start = requested != null
        ? startOfWeek(requested)
        : startOfWeek(now).add(const Duration(days: 7));
    final inputs = await _planInputs.load(start);
    final result = PlanEngine(knowledge).generate(
      goal: goal,
      startDate: start,
      recentWeeklyLoads: inputs.weeklyLoads,
      currentCtl: inputs.currentCtl,
      today: now,
    );

    final failure = result.failure;
    if (failure != null) {
      return {'error': failure.message, 'reason': failure.kind.name};
    }
    final plan = result.plan!;
    final proposalId = await _planTools.registerPlanDraft(
      goal,
      'take a ${plan.weeks.length}-week ${plan.sport} plan starting '
      '${TrainingDataTools._isoDate(plan.startDate)}',
    );
    return {
      'proposal_id': proposalId,
      'goal_type': plan.goalType,
      'sport': plan.sport,
      'start_date': TrainingDataTools._isoDate(plan.startDate),
      'baseline_weekly_load': plan.baselineLoad.round(),
      if (plan.sportMix.isNotEmpty) 'sport_mix': plan.sportMix,
      if (goal.isTriathlon) 'brick_every': goal.brickEvery,
      if (goal.isTriathlon) 'race_distance': goal.raceDistance,
      'weeks': [
        for (final week in plan.weeks)
          {
            'phase': week.phase,
            'start_date': TrainingDataTools._isoDate(week.startDate),
            'proposed_load': week.requestedLoad.round(),
            'load_factor': week.factor,
            'target_load': week.targetLoad.round(),
            if (week.limit != WeekLimit.none) 'limited_by': week.limit.name,
            if (week.warnings.isNotEmpty)
              'above_limits': [for (final l in week.warnings) l.name],
            'planned_load': week.plannedLoad,
            if (plan.sportMix.isNotEmpty)
              'planned_load_by_sport': week.loadBySport,
            'planned_minutes': week.totalMinutes,
            if (week.strengthSessions.isNotEmpty) ...{
              'strength_sessions': week.strengthSessions.length,
              'strength_minutes': week.strengthMinutes,
              'strength_load': week.strengthLoad,
            },
            'low_intensity_share': week.lowShare == null
                ? null
                : double.parse(week.lowShare!.toStringAsFixed(2)),
            'outside_80_20': week.outsideTolerance,
            if (week.projectedCtlEnd != null)
              'projected_ctl_end': double.parse(
                week.projectedCtlEnd!.toStringAsFixed(1),
              ),
            'sessions': [
              for (final s in week.sessions)
                {
                  'date': TrainingDataTools._isoDate(s.date),
                  'sport': s.sport,
                  'slot': s.slot.name,
                  'name': s.name,
                  'minutes': s.minutes,
                  'load': s.load,
                  if (isBrickRun(s))
                    'brick': brickStageOf(s.templateId)?.name ?? 'fixed',
                },
            ],
          },
      ],
      'note':
          'Engine output. proposed_load is a steady ramp (max weekly '
          'increase) held by the CTL and hours limits; target_load is that '
          'times the athlete\'s load_factor from the load graph. above_limits '
          'lists limits an athlete-set week exceeds (shown, not enforced). '
          'Ramp limits and the 80/20 tolerance are defaults from the '
          'training knowledge, not universal values. Strength sessions '
          '(slot "strength", sport WeightTraining) are counted apart: their '
          'small fixed TSS is not in planned_load, planned_minutes or the '
          '80/20 share. Nothing is saved: the '
          'athlete sees a card under your reply; Apply opens the plan '
          'preview, where they take the plan (or open the Plan screen).',
    };
  }

  /// The technique sets and drills the plan and Train now use.
  Future<Map<String, dynamic>> _swimTechnique(Map<String, dynamic> args) async {
    final knowledge = await _knowledge.load();
    final levelArg = args['level'];
    final level = SwimLevel.values.asNameMap()[levelArg];
    if (levelArg != null && (level == null || level == SwimLevel.basic)) {
      return {'error': 'level must be advanced or specialist.'};
    }
    final id = args['id'] as String?;
    final sets = [
      for (final s in knowledge.swimSets)
        if ((level == null || s.level == level) && (id == null || s.id == id))
          s,
    ];
    final drills = [
      for (final d in knowledge.drills.values)
        if (id == null
            ? level == null || d.levels.contains(level)
            : d.id == id || sets.any((s) => s.drillIds.contains(d.id)))
          d,
    ];
    if (id != null && sets.isEmpty && drills.isEmpty) {
      return {
        'error': 'Unknown id "$id".',
        'sets': [for (final s in knowledge.swimSets) s.id],
        'drills': knowledge.drills.keys.toList(),
      };
    }
    return {
      'sets': [
        for (final s in sets)
          {
            'id': s.id,
            'level': s.level.name,
            'shoulder_load': s.load,
            'name': s.text('en').name,
            'purpose': s.text('en').purpose,
            'when': s.text('en').when,
            'drills': s.drillIds.toList(),
            // At 60 minutes, the usual swim length.
            if (id != null)
              'steps': renderSwimSet(s, knowledge.drills, 60).description,
          },
      ],
      'drills': [
        for (final d in drills)
          {
            'id': d.id,
            'name': d.text('en').name,
            'equipment': d.equipment,
            'shoulder_load': d.shoulderLoad,
            'purpose': d.text('en').purpose,
            'how': d.text('en').how,
            'cue': d.text('en').cue,
            'common_fault': d.text('en').fault,
            'next_step': d.text('en').progression,
            'when': d.text('en').when,
          },
      ],
      'note':
          'Always follow a drill with normal swimming. Sets and drills with '
          'medium or high shoulder_load: stop on pain.',
    };
  }

  Future<Map<String, dynamic>> _sessionTemplate(
    Map<String, dynamic> args,
  ) async {
    final knowledge = await _knowledge.load();
    final rules = knowledge.rules;
    final ruleSummary = {
      'phases': rules.weekPhases,
      'week_multipliers': rules.weekMultipliers,
      'low_intensity_target': rules.lowIntensityTarget,
      'low_intensity_tolerance': rules.lowIntensityTolerance,
      'max_weekly_increase': rules.maxWeeklyIncrease,
      'max_ctl_ramp': rules.maxCtlRamp,
      'recovery_threshold': rules.recoveryThreshold,
    };

    final goalType = args['goal_type'] as String?;
    final slotName = args['slot'] as String?;
    final phase = args['phase'] as String?;
    if (slotName == SessionSlot.strength.name && phase != null) {
      return _strengthTemplate(phase);
    }
    if (goalType == null || slotName == null || phase == null) {
      return {
        'goals': knowledge.goals.keys.toList(),
        'slots': SessionSlot.values.map((s) => s.name).toList(),
        'phases': rules.weekPhases,
        'rules': ruleSummary,
        'note': 'Pass goal_type, slot and phase to get one template.',
      };
    }
    final slot = SessionSlot.values.asNameMap()[slotName];
    if (slot == null) {
      return {
        'error':
            'Unknown slot "$slotName". Use z2, intervals, long or strength.',
      };
    }
    try {
      final t = knowledge.templateFor(
        goalType,
        slot,
        phase,
        sport: (args['sport'] as String?) ?? 'Run',
      );
      return {
        'id': t.id,
        'name': t.name,
        'goal_type': t.goal,
        'slot': t.slot.name,
        'phase': phase,
        'tss_per_hour_assumed': t.tssPerHour,
        'low_intensity_share_of_time': t.lowShare,
        'structure': [for (final s in t.steps) _describeStep(s)],
        'rules': ruleSummary,
      };
    } on MissingTemplateException catch (error) {
      return {'error': error.toString()};
    }
  }

  /// The engine's built-in strength & mobility recipe for [phase].
  static Map<String, dynamic> _strengthTemplate(String phase) {
    final focus = strengthFocusForPhase(phase);
    final rules =
        'Strength & mobility (sport WeightTraining): heavy in build weeks '
        '(1-2 a week), one maintenance session in the $strengthPeakWeeks '
        'build weeks before a taper, mobility only in recovery and taper '
        'weeks, none in the race week. Training days only, never the day '
        'before an interval, long or openers session, never on a taper '
        'key-session day, not on consecutive days; preferred strength days '
        'first, then easy days. Its small fixed TSS is counted apart from '
        'the endurance target, the load graph and the 80/20 share.';
    if (focus == null) {
      return {
        'slot': 'strength',
        'phase': phase,
        'sessions': 0,
        'rules': rules,
      };
    }
    return {
      'id': strengthTemplateId(focus),
      'name': strengthName(focus),
      'slot': 'strength',
      'sport': strengthSport,
      'phase': phase,
      'focus': focus.name,
      'minutes': StrengthDose.minutesFor(focus),
      'tss_estimate': StrengthDose.loadFor(focus),
      'exercises': [
        for (final e in strengthExercises(focus))
          {'name': e.name, 'dose': e.dose, 'purpose': e.purpose},
      ],
      'rules': rules,
    };
  }

  static String _describeStep(StepSpec step) => switch (step) {
    FixedStep() => '${step.effort.minutes} min fixed',
    FillStep() => 'remaining time, steady',
    RepeatStep() =>
      '${step.min}-${step.max} x (${step.work.minutes} min hard / '
          '${step.rest.minutes} min easy)',
  };

  Future<Map<String, dynamic>> _syncFromIntervals(
    Map<String, dynamic> args,
  ) async {
    final range = _readRange(args, maxDays: TrainingDataTools._maxSummaryDays);
    if (range.error != null) return {'error': range.error};
    if (!_session.isConnected) {
      return {
        'error':
            'Not connected to Intervals.icu. The athlete needs to enter '
            'their API key on the Profile screen before anything can sync.',
      };
    }

    try {
      final result = await _syncService.syncRange(
        DateTime.parse(range.start),
        DateTime.parse(range.end),
      );
      return {
        'synced': {'start_date': range.start, 'end_date': range.end},
        'wellness_records': result.wellnessCount,
        'activities': result.activitiesCount,
        'planned_entries': result.eventsCount,
      };
    } catch (error) {
      return {'error': 'Sync failed: $error'};
    }
  }

  Future<Map<String, dynamic>> _planAdjustments() async {
    final proposals = await _adaptation.refresh();
    return {
      'date': TrainingDataTools._isoDate(_clock()),
      if (proposals.isNotEmpty)
        'proposal_ids': [for (final p in proposals) p.id],
      'adjustments': [
        for (final p in proposals)
          {
            'proposal_id': p.id,
            'kind': p.key!.split(':').first,
            'summary': p.summary,
          },
      ],
      if (proposals.isEmpty)
        'note':
            'Nothing to adjust: no missed sessions, no week far off its '
            'target, no readiness conflict (or the athlete dismissed them).',
      if (proposals.isNotEmpty) 'note': _notAppliedNote,
    };
  }

  static const _notAppliedNote =
      'Not applied: each proposal shows as a card with Apply / Dismiss. '
      'Tell the athlete what it would change; do not claim it is done.';

  Future<Map<String, dynamic>> _thresholdSuggestionsTool() async {
    final suggestions = await _thresholdSuggestions.load();
    return TrainingDataTools._compact({
      'suggestions': [
        for (final s in suggestions)
          TrainingDataTools._compact({
            'sport': s.sport.apiType,
            'field': s.field,
            'direction': s.direction.name,
            'current_value': TrainingDataTools._round(s.currentValue),
            'candidate_value': TrainingDataTools._round(s.candidateValue),
            'change_percent': TrainingDataTools._round(s.changeFraction * 100),
            'basis': s.basisKind.name,
            'effort_activity_ids': s.effortActivityIds,
          }),
      ],
      'note': suggestions.isEmpty
          ? 'No threshold suggestions right now.'
          : 'Review and apply in Insights → Performance curves; this tool '
                'cannot apply or dismiss one.',
    });
  }

  Future<Map<String, dynamic>> _weeklyReview(Map<String, dynamic> args) async {
    final raw = args['week_of'];
    final day = raw == null ? _clock() : TrainingDataTools._parseDate(raw);
    if (day == null) return {'error': 'week_of must be a date as YYYY-MM-DD.'};
    final summary = await WeeklyReviewSummaryLoader(
      activities: _activitiesRepository,
      planned: _eventsRepository,
      wellness: _wellnessRepository,
      plans: _plans,
      readiness: _readiness,
      clock: _clock,
    ).load(day);
    return {
      ...summary.toJson(),
      if (!summary.hasData)
        'note': 'Nothing done or planned in this week, or it is not cached.',
    };
  }

  Future<Map<String, dynamic>> _readinessToday() async {
    final r = (await _readiness.load()).readiness;
    String snake(String name) => name.replaceAllMapped(
      RegExp('[A-Z]'),
      (m) => '_${m[0]!.toLowerCase()}',
    );
    return TrainingDataTools._compact({
      'date': TrainingDataTools._isoDate(_clock()),
      'status': snake(r.level.name),
      'reasons': [for (final s in r.reasons) snake(s.kind.name)],
      'data_state': snake(r.dataState.name),
      'last_recorded_date': r.lastRecordedDate,
      'device_readiness': TrainingDataTools._round(r.deviceReadiness),
      // Only the signals the athlete left on: the others are not shown, so
      // they can't colour the advice.
      'signals_used': [for (final s in r.active) snake(s.kind.name)],
      'signals_switched_off': [
        for (final s in r.signals)
          if (s.rating == SignalRating.excluded) snake(s.kind.name),
      ],
      'signals': [
        for (final s in r.active)
          TrainingDataTools._compact({
            'signal': snake(s.kind.name),
            'rating': snake(s.rating.name),
            'value': TrainingDataTools._round(s.value),
            'unit': switch (s.kind) {
              ReadinessSignalKind.hrv => 'ms (rMSSD)',
              ReadinessSignalKind.restingHr => 'bpm',
              ReadinessSignalKind.sleep => 'hours',
              ReadinessSignalKind.form => 'CTL - ATL',
              ReadinessSignalKind.subjective => '1 good .. 4 bad',
              ReadinessSignalKind.load => 'ATL / CTL ratio',
              ReadinessSignalKind.device =>
                '0..100, from the athlete\'s device',
            },
            // HRV / resting HR: value is the median of the last
            // smoothing_days days, rated against the robust baseline
            // (median and MAD × 1.4826) of baseline_days values.
            'value_today_raw': TrainingDataTools._round(s.todayValue),
            'smoothing_days': s.smoothingDays,
            'baseline_mean': TrainingDataTools._round(s.mean),
            'baseline_sd': TrainingDataTools._round(s.sd),
            'baseline_days': s.baselineCount,
            'baseline_days_needed': s.baselineNeeded,
            'ok_bound': TrainingDataTools._round(s.okBound),
            'fatigue': s.fatigue,
            'soreness': s.soreness,
            'training_load_today_tss': TrainingDataTools._round(s.dayLoad),
          }),
      ],
      'note':
          'The athlete chose which signals count toward readiness '
          '(signals_used); do not base readiness advice on the ones switched '
          'off, even if get_daily_metrics shows them. '
          'Thresholds are defaults from the training knowledge, not medical '
          'advice. One day means little on its own; look at the trend with '
          'get_daily_metrics before a strong recommendation.',
    });
  }
}
