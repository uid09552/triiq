part of 'training_data_tools.dart';

/// The tool names, descriptions and input schemas.
extension _ToolSpecs on TrainingDataTools {
  /// The tool definitions behind [build], in the order the model sees them.
  List<Tool> _buildTools() => [
    _tool(
      name: 'get_athlete_context',
      description:
          'Today\'s date, the athlete identity, which date ranges are cached '
          'locally, and the athlete\'s current thresholds (FTP, LTHR, max HR, '
          'threshold pace, zone boundaries) per sport as recorded on their '
          'most recent activity. Call this first — it is cheap and it stops '
          'you guessing the date or the thresholds.',
      schema: const {'type': 'object', 'properties': <String, dynamic>{}},
      run: (_) => _athleteContext(),
    ),
    _tool(
      name: 'get_daily_metrics',
      description:
          'Day-by-day load and wellness: CTL, ATL, TSB, ramp rate, resting '
          'HR, HRV, sleep, weight and the subjective scores the athlete logs '
          '(fatigue, soreness, stress, mood, motivation). Use for readiness, '
          'recovery and fitness-trend questions. Max '
          '$TrainingDataTools._maxMetricDays days per call.',
      schema: TrainingDataTools._rangeSchema(),
      run: (args) => _dailyMetrics(args),
    ),
    _tool(
      name: 'get_nutrition',
      description:
          'Per day: calories and macros the athlete logged in Intervals.icu '
          '(eaten), and calories, carbs used and carbs taken in during '
          'training (from activities). Resting burn is not included. Use for '
          'fuelling and "did I eat enough" questions. Describe what the data '
          'shows; never set calorie or weight-loss targets, and point to a '
          'dietitian or doctor for anything beyond fuelling training. Max '
          '$TrainingDataTools._maxMetricDays days per call.',
      schema: TrainingDataTools._rangeSchema(),
      run: (args) => _nutrition(args),
    ),
    _tool(
      name: 'get_plan_adjustments',
      description:
          'Where the athlete has drifted from the saved plan and what the '
          'app suggests: missed sessions this week (move later in the week '
          'or let go), a just-finished week well off its target load (adjust '
          "next week), and today's hard session on a low-readiness day "
          '(swap or move). Each comes back as a **proposal** the athlete '
          'applies or dismisses — the same cards Today shows. Call it when '
          'the athlete says they missed a session or asks what to do about '
          'the rest of the week. Never applies anything.',
      schema: const {'type': 'object', 'properties': <String, dynamic>{}},
      run: (_) => _planAdjustments(),
    ),
    _tool(
      name: 'get_fitness_forecast',
      description:
          'CTL / ATL / form projected forward from the planned sessions '
          '(days with nothing planned count as rest), the race calendar '
          'with the forecast form on each race day, the season blocks '
          '(build, taper, race, recovery) and race-calendar conflicts. Use '
          'for "what will my form be on race day" and season-planning '
          'questions. Read-only; an estimate.',
      schema: const {'type': 'object', 'properties': <String, dynamic>{}},
      run: (_) => _seasonTools.fitnessForecast(),
    ),
    _tool(
      name: 'get_health_status',
      description:
          'Whether the athlete is logged as sick or injured (Intervals.icu '
          'SICK / INJURED events), the return-to-training ramp, and the '
          'changes proposed to the planned sessions (rest, easier, '
          'cross-training). The athlete applies them on the Season screen; '
          'you cannot. Read-only.',
      schema: const {'type': 'object', 'properties': <String, dynamic>{}},
      run: (_) => _seasonTools.healthStatus(),
    ),
    _tool(
      name: 'get_race_prediction',
      description:
          'Predicted finish time, per-leg pacing targets and a fuelling '
          'plan for a race, from the athlete\'s power and pace curves, CTL '
          'and forecast race-day form. race is one of: '
          '${RaceSpec.presets.map((p) => p.id).join(', ')}. Optional '
          'race_date (YYYY-MM-DD) to include the forecast form, hot (bool). '
          'Legs without data come back in missing_legs. A 5 or 10 km run also '
          'returns range_seconds, confidence and evidence: quote the range, '
          'not only the point. A model estimate — say so. Read-only.',
      schema: {
        'type': 'object',
        'properties': {
          'race': {'type': 'string'},
          'race_date': {'type': 'string'},
          'hot': {'type': 'boolean'},
        },
        'required': ['race'],
      },
      run: (args) => _seasonTools.racePrediction(args),
    ),
    _tool(
      name: 'get_bricks',
      description:
          'Brick sessions (bike then run, swim then bike) from recent '
          'days: the transition time and, where the run stream is cached, '
          'how quickly the legs settled and whether the first 10 minutes '
          'were slower or costlier than the rest. Optional days (default '
          '60). Read-only.',
      schema: {
        'type': 'object',
        'properties': {
          'days': {'type': 'integer'},
        },
      },
      run: (args) => _seasonTools.bricks(args),
    ),
    _tool(
      name: 'remember_preference',
      description:
          'Saves one standing preference or constraint the athlete just '
          'stated or asked you to remember — e.g. "No hard sessions on '
          'Fridays", "Swim only in the mornings", "Right knee: no '
          'downhill running". Call it only when the athlete says so '
          '("remember that…", "I never…", "always…"); never to store '
          'facts you can read from their data or things you guessed. One '
          'short sentence in their words. It is listed under More → '
          'Trainer memory where they can delete it, and you must tell '
          'them you saved it.',
      schema: {
        'type': 'object',
        'properties': {
          'text': {
            'type': 'string',
            'description': 'The preference, one short sentence.',
          },
        },
        'required': ['text'],
      },
      run: (args) async {
        try {
          final item = await _memory.add(
            '${args['text'] ?? ''}',
            fromAgent: true,
          );
          if (item == null) return {'error': 'Nothing to remember.'};
          return {'saved': true, 'id': item.id, 'text': item.text};
        } on MemoryFullException catch (e) {
          return {'error': '$e'};
        }
      },
    ),
    _tool(
      name: 'forget_preference',
      description:
          'Removes a remembered preference by its id (shown in the '
          '"remember" context block). Call it when the athlete says a '
          'preference no longer applies, and tell them you removed it.',
      schema: {
        'type': 'object',
        'properties': {
          'id': {'type': 'string'},
        },
        'required': ['id'],
      },
      run: (args) async {
        final removed = await _memory.remove('${args['id'] ?? ''}');
        return removed
            ? {'removed': true}
            : {'error': 'No remembered preference with that id.'};
      },
    ),
    _tool(
      name: 'get_fatigue_warning',
      description:
          'The multi-day fatigue early warning: whether HRV, resting HR, '
          'sleep, form, CTL ramp rate and the logged fatigue/soreness scores '
          'have stayed off on enough of the last 5 days to matter (level '
          'none / watch / warning, with how many days each signal was off). '
          'Complements get_readiness, which rates only today. Call it '
          'when the athlete feels flat or asks if they are overdoing it. '
          'Read-only.',
      schema: const {'type': 'object', 'properties': <String, dynamic>{}},
      run: (_) async => (await FatigueWarningService(
        wellness: _wellnessRepository,
        clock: _clock,
      ).load()).toJson(),
    ),
    _tool(
      name: 'get_readiness',
      description:
          "Today's readiness status (ready / caution / back_off), computed "
          "on the device from today's HRV, resting HR, sleep, form and the "
          "logged fatigue/soreness against the athlete's own 60-day "
          'baselines — the same result as the readiness tile on Today, over '
          'only the signals the athlete has left switched on. Each '
          'signal comes with its value, baseline and rating, plus whether '
          "today's wearable data has arrived. Check it before advising on a "
          'hard session today. Read-only.',
      schema: const {'type': 'object', 'properties': <String, dynamic>{}},
      run: (_) => _readinessToday(),
    ),
    _tool(
      name: 'get_weekly_review',
      description:
          'One Monday–Sunday week reviewed against its plan — the same '
          'figures as the weekly-review notification: load vs the plan '
          "week's target TSS, time per sport vs the athlete's weekly "
          'targets, planned / completed / missed sessions and whether the '
          'key session was done, CTL change and form at week end, whether '
          'the CTL ramp is above usual, ready / caution / back-off day '
          'counts with the HRV and resting-HR direction, and next week '
          '(target TSS, phase, key sessions, races). The right tool for '
          '"how was my week". Defaults to the current week. Read-only.',
      schema: const {
        'type': 'object',
        'properties': {
          'week_of': {
            'type': 'string',
            'description':
                'Any day of the week to review, as YYYY-MM-DD. Defaults to '
                'today (the current week).',
          },
        },
      },
      run: (args) => _weeklyReview(args),
    ),
    _tool(
      name: 'get_threshold_suggestions',
      description:
          "Current threshold suggestions: a candidate ride FTP, run or swim "
          "threshold pace derived from the athlete's performance curves, "
          'each with the current and candidate value, percent change, '
          'direction and the data it came from. Read-only — this tool never '
          "writes a threshold. When the athlete asks about one, explain it "
          "from these figures and point them to Insights → Performance curves to "
          'review and apply it there; you cannot apply or dismiss it '
          'yourself.',
      schema: const {'type': 'object', 'properties': <String, dynamic>{}},
      run: (_) => _thresholdSuggestionsTool(),
    ),
    _tool(
      name: 'get_activities',
      description:
          'Completed sessions in a date range: sport, duration, distance, '
          'training load, intensity factor, average/max HR, average power, '
          'decoupling, RPE and time in each intensity domain. Use for '
          'questions about specific workouts. For trends or weekly totals '
          'use get_training_summary instead — it is far cheaper.',
      schema: {
        'type': 'object',
        'properties': {
          ...TrainingDataTools._rangeProperties(),
          'sport': {
            'type': 'string',
            'description':
                'Optional Intervals.icu activity type to filter on, e.g. '
                '"Run", "Ride", "Swim", "VirtualRide". Case-insensitive.',
          },
          'limit': {
            'type': 'integer',
            'description':
                'Maximum activities to return, newest first. Defaults to '
                '$TrainingDataTools._defaultActivityLimit, capped at $TrainingDataTools._maxActivityLimit.',
          },
        },
        'required': ['start_date', 'end_date'],
      },
      run: (args) => _activities(args),
    ),
    _tool(
      name: 'get_planned_workouts',
      description:
          'Planned calendar entries in a date range: prescribed workouts, '
          'races, notes, holidays and illness markers, with their target '
          'load, duration and description. This is what the athlete (or '
          'their coach) intends to do, as opposed to what they did.',
      schema: TrainingDataTools._rangeSchema(),
      run: (args) => _plannedWorkouts(args),
    ),
    _tool(
      name: 'get_training_summary',
      description:
          'Aggregated training over a range, bucketed by week or month: '
          'completed vs planned load, session count, duration and distance, '
          'a breakdown per sport, the low/moderate/high intensity split, and '
          'CTL/ATL/TSB at the end of each bucket. The right tool for "how has '
          'my training been", 80/20 checks and load progression. Max '
          '$TrainingDataTools._maxSummaryDays days per call.',
      schema: {
        'type': 'object',
        'properties': {
          ...TrainingDataTools._rangeProperties(),
          'group_by': {
            'type': 'string',
            'enum': ['week', 'month'],
            'description': 'Bucket size. Defaults to "week".',
          },
        },
        'required': ['start_date', 'end_date'],
      },
      run: (args) => _trainingSummary(args),
    ),
    _tool(
      name: 'get_training_guidance',
      description:
          'Searches the athlete\'s own training reference (80/20 intensity '
          'distribution, TSS/CTL/ATL/TSB, thresholds, recovery, tapering, '
          'race pacing) and returns the matching sections verbatim. Consult '
          'it before giving a recommendation. Call with an empty topic to '
          'list the available sections.',
      schema: const {
        'type': 'object',
        'properties': {
          'topic': {
            'type': 'string',
            'description':
                'What to look up, e.g. "ramp rate", "recovery week", '
                '"aerobic decoupling", "taper". Empty lists all sections.',
          },
        },
      },
      run: (args) => _trainingGuidance(args),
    ),
    _tool(
      name: 'generate_training_plan',
      description:
          'Builds a training plan of 2-16 weeks with the plan engine: a '
          'proposed weekly load that ramps steadily from the athlete\'s '
          'recent completed load (default max +10%/week, held by CTL and '
          'hours limits), scaled per week by the load graph\'s factors; the '
          'sessions per weekday (per sport for triathlon) and the 80/20 '
          'check per week. ALL plan numbers come from here — never compute '
          'or adjust them yourself. Omitted arguments fall back to the '
          'athlete\'s saved goal, including the load graph. Nothing is '
          'written anywhere; the athlete confirms a plan on the Plan screen. '
          'Returns an error naming what is missing (for example a baseline '
          'weekly load) or which argument is invalid.',
      schema: const {
        'type': 'object',
        'properties': {
          'goal_type': {
            'type': 'string',
            'description': 'For example long_distance or short_event.',
          },
          'sport': {'type': 'string', 'description': 'Run, Ride or Triathlon.'},
          'weeks': {
            'type': 'integer',
            'description':
                'Plan length, 2-16. Default: 8, or the weeks until the '
                'event date.',
          },
          'sport_mix': {
            'type': 'object',
            'description':
                'Triathlon only: % of weekly load per sport, 5% steps, '
                'total 100, e.g. {"Swim": 15, "Ride": 50, "Run": 35}.',
          },
          'load_factors': {
            'type': 'array',
            'items': {'type': 'number'},
            'description':
                'Per week, 0.8-1.2: share of the proposed load (1.0 = the '
                'proposal). A week >10% below the one before becomes a '
                'recovery week.',
          },
          'weekdays': {
            'type': 'array',
            'items': {'type': 'integer'},
            'description': 'Training days, Monday=1 .. Sunday=7.',
          },
          'weekly_hours': {'type': 'number'},
          'baseline_weekly_load': {
            'type': 'number',
            'description':
                'Typical weekly TSS, only when history is too short.',
          },
          'start_date': {
            'type': 'string',
            'description':
                'YYYY-MM-DD; moved to that week\'s Monday. Default: next '
                'Monday.',
          },
          'strength_per_week': {
            'type': 'integer',
            'description':
                'Strength & mobility sessions per week, 0-2 (default: the '
                'saved goal\'s, else 0). The engine sets their phase, '
                'day and content.',
          },
          'brick_every': {
            'type': 'integer',
            'description':
                'Triathlon only: a run off the long ride every N build '
                'weeks; 0 none, 1 weekly, 2 every 2nd week (default: the '
                'saved goal\'s, else 2).',
          },
          'race_distance': {
            'type': 'string',
            'description':
                'Triathlon only, sizes the bricks: sprint, olympic, half70 '
                'or full140.',
          },
        },
      },
      run: (args) => _generatePlan(args),
    ),
    _tool(
      name: 'get_swim_technique',
      description:
          'Freestyle technique sets and drills for advanced and specialist '
          'swimmers: purpose, how, cue, common fault and equipment. Optional '
          'level (advanced, specialist) and id (a set or drill; a set id also '
          'returns its steps). Read-only.',
      schema: const {
        'type': 'object',
        'properties': {
          'level': {'type': 'string'},
          'id': {'type': 'string'},
        },
      },
      run: (args) => _swimTechnique(args),
    ),
    _tool(
      name: 'get_session_template',
      description:
          'The session recipe behind a plan session: name, intended '
          'intensity mix, the steps, plus the block rules (week multipliers, '
          '80/20 target). Use it to explain why a session looks the way it '
          'does. With no arguments it lists the known goals, slots and '
          'phases.',
      schema: const {
        'type': 'object',
        'properties': {
          'goal_type': {'type': 'string'},
          'slot': {
            'type': 'string',
            'description': 'z2, intervals, long or strength.',
          },
          'phase': {
            'type': 'string',
            'description': 'build, build_plus, peak or recovery.',
          },
          'sport': {
            'type': 'string',
            'description': 'Run, Ride or Swim (default Run).',
          },
        },
      },
      run: (args) => _sessionTemplate(args),
    ),
    _tool(
      name: 'get_training_plan',
      description:
          'The athlete\'s saved goal, the load graph (per week: proposed '
          'TSS, target TSS, share of the proposal, allowed TSS range, phase, '
          'limits exceeded) and the current plan: weeks with target, planned '
          'and actual TSS, and every session with its session_id, date, '
          'sport, type, minutes, TSS and whether it was sent to '
          'Intervals.icu. Read-only. Call it before proposing any change to '
          'the graph or a session.',
      schema: const {'type': 'object', 'properties': {}},
      run: (_) => _planTools.getTrainingPlan(),
    ),
    _tool(
      name: 'propose_load_curve',
      description:
          'Proposes a change to the load graph — the athlete applies or '
          'dismisses it with a card; nothing is saved by this call. Edits '
          'apply on top of the saved graph: set_weeks (TSS or percent of '
          'the proposal, each week within its allowed range on a 5-TSS '
          'grid), recovery_weeks (each set to the bottom of its range), '
          'weeks (plan length 2-16), sport_mix (triathlon), ramp_percent '
          '(weekly increase 0-15), hold_every_4th, reset. Returns '
          'the resulting graph with phases and warnings, or an error naming '
          'the allowed range.',
      schema: const {
        'type': 'object',
        'properties': {
          'set_weeks': {
            'type': 'array',
            'items': {
              'type': 'object',
              'properties': {
                'week': {'type': 'integer', 'description': '1-based.'},
                'tss': {'type': 'number'},
                'percent': {
                  'type': 'number',
                  'description': 'Share of the proposed TSS, 80-120.',
                },
              },
            },
          },
          'recovery_weeks': {
            'type': 'array',
            'items': {'type': 'integer'},
            'description': '1-based weeks to drop to recovery level.',
          },
          'weeks': {'type': 'integer'},
          'sport_mix': {
            'type': 'object',
            'description': '{"Swim": 15, "Ride": 50, "Run": 35}',
          },
          'reset': {'type': 'boolean'},
          'ramp_percent': {
            'type': 'integer',
            'description': 'Weekly increase of the proposal, 0-15.',
          },
          'hold_every_4th': {
            'type': 'boolean',
            'description': 'Hold weeks 4, 8, 12... flat (default on).',
          },
        },
      },
      run: (args) => _planTools.proposeLoadCurve(args),
    ),
    _tool(
      name: 'propose_session_change',
      description:
          'Proposes moving one session of the current plan to another date '
          'inside the plan, or removing it. Only sessions from today on. '
          'The athlete applies or dismisses it with a card; nothing changes '
          'from this call. Use session_id from get_training_plan.',
      schema: const {
        'type': 'object',
        'properties': {
          'session_id': {'type': 'integer'},
          'action': {
            'type': 'string',
            'enum': ['move', 'remove'],
          },
          'date': {'type': 'string', 'description': 'YYYY-MM-DD, for a move.'},
        },
        'required': ['session_id', 'action'],
      },
      run: (args) => _planTools.proposeSessionChange(args),
    ),
    _tool(
      name: 'get_performance_curve',
      description:
          'Best efforts per duration (power, heart rate) or per distance '
          '(pace) for one sport: this season (s0), last season (s1) and the '
          'last 42 days, at fixed key points, with the session that set '
          'each, plus the model Intervals.icu fits (FTP/CP/W\'/Pmax for '
          'power, critical speed/D\' for pace) against the threshold in the '
          'athlete\'s settings. Use for "am I getting faster" questions. '
          'Read-only; fetches from Intervals.icu only when nothing is cached '
          'or a newer activity of the sport arrived.',
      schema: const {
        'type': 'object',
        'properties': {
          'sport': {
            'type': 'string',
            'enum': ['Ride', 'Run', 'Swim'],
          },
          'metric': {
            'type': 'string',
            'enum': ['power', 'pace', 'hr'],
          },
        },
        'required': ['sport', 'metric'],
      },
      run: (args) => _performanceCurve(args),
    ),
    _tool(
      name: 'search_app_features',
      description:
          'Searches the TriIQ app itself: its pages, tabs and settings. For '
          '"how do I…", "where is…", "can the app…" questions. Returns up to '
          '5 matches, best first, each with an id, the localized title, the '
          'breadcrumb path (e.g. "Insights › Durability") and `docs`, the '
          'matching part of the app\'s own documentation. Answer from '
          '`docs`; never describe a feature it does not mention.',
      schema: const {
        'type': 'object',
        'properties': {
          'query': {
            'type': 'string',
            'description':
                'A few words for the feature, English or German, e.g. '
                '"durability", "dark mode", "Wochenrückblick '
                'Benachrichtigung".',
          },
        },
        'required': ['query'],
      },
      run: (args) => _appFeatures.search(args),
    ),
    _tool(
      name: 'open_app_page',
      description:
          'Offers the athlete a button under your reply that opens one app '
          'page (an id from search_app_features). It does not navigate: '
          'the page opens only when the athlete taps the button.',
      schema: const {
        'type': 'object',
        'properties': {
          'destination_id': {
            'type': 'string',
            'description': 'An id from search_app_features.',
          },
        },
        'required': ['destination_id'],
      },
      run: (args) => _appFeatures.open(args),
    ),
    _tool(
      name: 'sync_from_intervals',
      description:
          'Fetches a date range from Intervals.icu into the local cache. The '
          'only tool that syncs date ranges. Use it when get_athlete_context '
          'shows the dates you need are not cached, or when the athlete asks '
          'for fresh data. Sync the range you need, not the whole history.',
      schema: TrainingDataTools._rangeSchema(),
      run: (args) => _syncFromIntervals(args),
    ),
  ];
}
