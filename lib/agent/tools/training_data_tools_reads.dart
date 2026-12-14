part of 'training_data_tools.dart';

/// The read tools: athlete context, metrics, activities, summaries, curves
/// and guidance from the local cache.
extension _ReadToolHandlers on TrainingDataTools {
  // ---------------------------------------------------------------- tools

  Future<Map<String, dynamic>> _athleteContext() async {
    final now = _clock();
    final recentActivities = await _activitiesRepository.getRange(
      TrainingDataTools._isoDate(now.subtract(const Duration(days: 365))),
      TrainingDataTools._isoDate(now),
    );

    // Thresholds aren't cached in their own right, but every activity
    // carries the ones that were in force when it was analysed — so the
    // newest activity per sport is the athlete's current setup for it,
    // without another API call.
    final thresholdsBySport = <String, Map<String, dynamic>>{};
    for (final activity in recentActivities) {
      final sport = activity.type;
      if (sport == null) continue;
      final raw = activity.raw;
      final entry = TrainingDataTools._compact({
        'sport': sport,
        'as_of': activity.date,
        'ftp': raw['icu_ftp'] ?? raw['icu_pm_ftp'],
        'w_prime': raw['icu_w_prime'],
        'lthr': raw['lthr'],
        'max_hr': raw['athlete_max_hr'],
        'resting_hr': raw['icu_resting_hr'],
        'threshold_pace_m_per_s': raw['threshold_pace'],
        'weight_kg': raw['icu_weight'],
        'power_zones_percent_ftp': raw['icu_power_zones'],
        'hr_zones_bpm': raw['icu_hr_zones'],
        'pace_zones': raw['pace_zones'],
      });
      // getRange is ordered oldest first, so later rows win.
      if (entry.length > 2) thresholdsBySport[sport] = entry;
    }

    return {
      'today': TrainingDataTools._isoDate(now),
      'weekday': TrainingDataTools._weekdayName(now.weekday),
      'athlete': TrainingDataTools._compact({
        'name': _session.athleteName,
        'id': _session.athleteId,
        'intervals_connected': _session.isConnected,
      }),
      'units': {
        'distance': 'metres',
        'duration': 'seconds',
        'speed': 'metres per second',
        'load': 'TSS-equivalent training load',
      },
      'cached_ranges': await cachedRanges(),
      'thresholds': thresholdsBySport.values.toList(),
      'notes': thresholdsBySport.isEmpty
          ? 'No activities cached in the last year, so no thresholds could '
                'be read. Sync before relying on FTP/LTHR/pace.'
          : 'Thresholds are read from the most recent activity per sport '
                'and are only as current as that activity.',
    };
  }

  Future<Map<String, dynamic>> _nutrition(Map<String, dynamic> args) async {
    final range = _readRange(args, maxDays: TrainingDataTools._maxMetricDays);
    if (range.error != null) return {'error': range.error};
    final wellness = await _wellnessRepository.getRange(range.start, range.end);
    final activities = await _activitiesRepository.getRange(
      range.start,
      range.end,
    );
    final days = energyDays(
      DateTime.parse(range.start),
      DateTime.parse(range.end),
      wellness,
      activities,
    );
    final s = EnergySummary(days);
    return {
      'range': {'start_date': range.start, 'end_date': range.end},
      'days': [
        for (final d in days)
          if (d.hasIntake || d.sessions > 0)
            {
              'date': isoDate(d.date),
              'eaten_kcal': ?d.eatenKcal,
              'carbs_g': ?d.carbsG?.round(),
              'protein_g': ?d.proteinG?.round(),
              'fat_g': ?d.fatG?.round(),
              'training_kcal': d.trainingKcal,
              if (d.carbsUsedG > 0) 'carbs_used_g': d.carbsUsedG,
              if (d.carbsTakenG > 0) 'carbs_taken_in_session_g': d.carbsTakenG,
            },
      ],
      'logged_days': s.loggedDays,
      'avg_eaten_kcal_on_logged_days': ?s.avgEatenKcal?.round(),
      'avg_training_kcal_per_day': ?s.avgTrainingKcal?.round(),
      'note': s.loggedDays == 0
          ? 'Nothing eaten is logged for this range. Intervals.icu gets '
                'intake from a connected food app or manual wellness '
                'entries; say so rather than guessing.'
          : 'Averages of eaten calories count only logged days. Resting '
                'burn is not included, so eaten minus training is not '
                'an energy balance.',
    };
  }

  Future<Map<String, dynamic>> _dailyMetrics(Map<String, dynamic> args) async {
    final range = _readRange(args, maxDays: TrainingDataTools._maxMetricDays);
    if (range.error != null) return {'error': range.error};

    final records = await _wellnessRepository.getRange(range.start, range.end);
    return {
      'range': {'start_date': range.start, 'end_date': range.end},
      'days': records.map(_dailyMetricsRow).toList(),
      if (records.isEmpty)
        'note':
            'No wellness records cached for this range. Either nothing was '
            'synced or the athlete logged nothing.',
    };
  }

  Map<String, dynamic> _dailyMetricsRow(LocalWellness record) {
    final raw = record.raw;
    final ctl = record.ctl;
    final atl = record.atl;
    return TrainingDataTools._compact({
      'date': record.date,
      'ctl': TrainingDataTools._round(ctl),
      'atl': TrainingDataTools._round(atl),
      'tsb': ctl != null && atl != null
          ? TrainingDataTools._round(ctl - atl)
          : null,
      'ramp_rate': TrainingDataTools._round(record.rampRate),
      'resting_hr': raw['restingHR'],
      'hrv': TrainingDataTools._round(TrainingDataTools._asDouble(raw['hrv'])),
      'hrv_sdnn': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['hrvSDNN']),
      ),
      'sleep_secs': raw['sleepSecs'],
      'sleep_score': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['sleepScore']),
      ),
      'sleep_quality': raw['sleepQuality'],
      'avg_sleeping_hr': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['avgSleepingHR']),
      ),
      'weight_kg': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['weight']),
      ),
      'readiness': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['readiness']),
      ),
      'soreness': raw['soreness'],
      'fatigue': raw['fatigue'],
      'stress': raw['stress'],
      'mood': raw['mood'],
      'motivation': raw['motivation'],
      'injury': raw['injury'],
      'spo2': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['spO2']),
      ),
      'respiration': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['respiration']),
      ),
      'vo2max': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['vo2max']),
      ),
      'kcal_consumed': raw['kcalConsumed'],
      'comments': raw['comments'],
    });
  }

  Future<Map<String, dynamic>> _activities(Map<String, dynamic> args) async {
    final range = _readRange(args, maxDays: TrainingDataTools._maxActivityDays);
    if (range.error != null) return {'error': range.error};

    final sport = (args['sport'] as String?)?.trim().toLowerCase();
    final limit =
        ((args['limit'] as num?)?.toInt() ??
                TrainingDataTools._defaultActivityLimit)
            .clamp(1, TrainingDataTools._maxActivityLimit);

    var records = await _activitiesRepository.getRange(range.start, range.end);
    if (sport != null && sport.isNotEmpty) {
      records = records
          .where((a) => (a.type ?? '').toLowerCase() == sport)
          .toList();
    }
    final total = records.length;
    // Newest first, so a truncated answer keeps the most relevant sessions.
    final selected = records.reversed.take(limit).toList();

    return {
      'range': {'start_date': range.start, 'end_date': range.end},
      if (sport != null && sport.isNotEmpty) 'sport_filter': args['sport'],
      'total_matching': total,
      'returned': selected.length,
      if (selected.length < total)
        'note':
            'Truncated to the $limit most recent of $total matching '
            'activities. Narrow the range or use get_training_summary.',
      'intensity_model': TrainingDataTools.intensityModelNote,
      'activities': selected.map(_activityRow).toList(),
    };
  }

  Map<String, dynamic> _activityRow(LocalActivity activity) {
    final raw = activity.raw;
    final intensity = intensityOf(raw);
    return TrainingDataTools._compact({
      'id': activity.id,
      'date': activity.date,
      'sport': activity.type,
      'name': activity.name,
      'moving_time_s': activity.movingTime,
      'elapsed_time_s': raw['elapsed_time'],
      'distance_m': TrainingDataTools._round(activity.distance),
      'training_load': activity.trainingLoad,
      'intensity_factor': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['icu_intensity']),
      ),
      'average_watts': raw['icu_average_watts'],
      'weighted_average_watts': raw['icu_weighted_avg_watts'],
      'average_hr': raw['average_heartrate'],
      'max_hr': raw['max_heartrate'],
      'average_speed_m_per_s': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['average_speed']),
      ),
      'gap_m_per_s': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['gap']),
      ),
      'elevation_gain_m': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['total_elevation_gain']),
      ),
      'decoupling_percent': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['decoupling']),
      ),
      'efficiency_factor': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['icu_efficiency_factor']),
      ),
      'polarization_index': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['polarization_index']),
      ),
      'rpe': raw['icu_rpe'],
      'session_rpe': raw['session_rpe'],
      'feel': raw['feel'],
      'race': raw['race'],
      'indoor': raw['trainer'],
      'compliance_percent': TrainingDataTools._round(
        TrainingDataTools._asDouble(raw['compliance']),
      ),
      'description': TrainingDataTools._truncate(
        raw['description'] as String?,
        400,
      ),
      'intensity_s': intensity == null
          ? null
          : {
              'low': intensity.low,
              'moderate': intensity.moderate,
              'high': intensity.high,
              'source': intensity.source,
            },
    });
  }

  Future<Map<String, dynamic>> _plannedWorkouts(
    Map<String, dynamic> args,
  ) async {
    final range = _readRange(args, maxDays: TrainingDataTools._maxActivityDays);
    if (range.error != null) return {'error': range.error};

    final records = await _eventsRepository.getRange(range.start, range.end);
    return {
      'range': {'start_date': range.start, 'end_date': range.end},
      'planned': records.map(_plannedRow).toList(),
      if (records.isEmpty)
        'note': 'Nothing planned in this range, or the range was never synced.',
    };
  }

  Map<String, dynamic> _plannedRow(LocalEvent event) =>
      TrainingDataTools._compact({
        'id': event.id,
        'date': event.date,
        'category': event.category,
        'is_training': event.isTraining,
        'sport': event.type,
        'name': event.name,
        'description': TrainingDataTools._truncate(event.description, 600),
        'planned_load': event.plannedLoad,
        'planned_time_s': event.plannedTime,
        'planned_distance_m': TrainingDataTools._round(event.plannedDistance),
        'indoor': event.indoor,
        if (event.isPlanSession) 'source': 'triiq_plan',
        if (event.isPlanSession) 'sent_to_intervals': event.planSessionSent,
      });

  Future<Map<String, dynamic>> _trainingSummary(
    Map<String, dynamic> args,
  ) async {
    final range = _readRange(args, maxDays: TrainingDataTools._maxSummaryDays);
    if (range.error != null) return {'error': range.error};

    final groupBy = (args['group_by'] as String?)?.trim().toLowerCase();
    if (groupBy != null &&
        groupBy.isNotEmpty &&
        groupBy != 'week' &&
        groupBy != 'month') {
      return {'error': 'group_by must be "week" or "month".'};
    }
    final byMonth = groupBy == 'month';

    final activities = await _activitiesRepository.getRange(
      range.start,
      range.end,
    );
    final events = await _eventsRepository.getRange(range.start, range.end);
    final wellness = await _wellnessRepository.getRange(range.start, range.end);

    final buckets = <String, _Bucket>{};
    _Bucket bucketFor(String date) {
      final key = byMonth
          ? TrainingDataTools._monthKey(date)
          : TrainingDataTools._weekKey(date);
      return buckets.putIfAbsent(key, () => _Bucket(key));
    }

    for (final activity in activities) {
      final bucket = bucketFor(activity.date)..add(activity, intensityOf);
      bucket.end = TrainingDataTools._maxIso(bucket.end, activity.date);
    }
    for (final event in events) {
      if (!event.isTraining) continue;
      bucketFor(event.date).plannedLoad += event.plannedLoad ?? 0;
    }
    for (final record in wellness) {
      bucketFor(record.date).addWellness(record);
    }

    final ordered = buckets.values.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return {
      'range': {'start_date': range.start, 'end_date': range.end},
      'group_by': byMonth ? 'month' : 'week',
      'intensity_model': TrainingDataTools.intensityModelNote,
      'buckets': ordered.map((b) => b.toJson()).toList(),
      'totals': {
        'completed_load': ordered.fold<int>(0, (sum, b) => sum + b.load),
        'planned_load': ordered.fold<int>(0, (sum, b) => sum + b.plannedLoad),
        'sessions': ordered.fold<int>(0, (sum, b) => sum + b.sessions),
        'moving_time_s': ordered.fold<int>(0, (sum, b) => sum + b.movingTime),
      },
      if (ordered.isEmpty)
        'note':
            'Nothing cached in this range — sync it before drawing '
            'conclusions.',
    };
  }

  Future<Map<String, dynamic>> _performanceCurve(
    Map<String, dynamic> args,
  ) async {
    final sport = CurveSport.fromName(args['sport'] as String?);
    final metric = CurveMetric.fromName(args['metric'] as String?);
    if (sport == null || metric == null) {
      return {
        'error': 'sport must be Ride, Run or Swim; metric power, pace or hr.',
      };
    }
    PerformanceCurves curves;
    String? note;
    try {
      curves = await _performanceCurves.load(sport, metric);
    } catch (error) {
      final cached = await _performanceCurves.cached(sport, metric);
      if (cached == null) {
        return {'error': 'Could not fetch the curves: $error'};
      }
      curves = cached;
      note = 'Fetching fresh curves failed; these are the cached ones.';
    }
    if (curves.isEmpty) {
      return {
        'sport': sport.apiType,
        'metric': metric.name,
        'note': 'No efforts for this sport and metric.',
      };
    }

    final unitMetres = paceUnitMetres(sport);
    Map<String, dynamic> point(CurvePoint p) {
      final activity = p.activityId == null
          ? null
          : curves.activities[p.activityId];
      return TrainingDataTools._compact({
        metric.byDistance ? 'distance_m' : 'duration_s': p.x,
        if (metric.byDistance) ...{
          'time_s': p.value,
          'pace': formatPace(p.x / p.value, per: unitMetres),
        } else
          'value': p.value,
        'activity_id': p.activityId,
        'date': activity?.date,
        'name': activity?.name,
      });
    }

    final settings = _session.settingsForSport(sport.apiType);
    final model = curves.period('s0')?.model;
    Map<String, dynamic>? gap;
    if (metric == CurveMetric.power &&
        model?.ftp != null &&
        (settings?.ftp ?? 0) > 0) {
      final ftp = settings!.ftp!;
      gap = {
        'model_ftp': model!.ftp,
        'settings_ftp': ftp,
        'difference_w': model.ftp! - ftp,
        'difference_pct': ((model.ftp! / ftp - 1) * 1000).round() / 10,
      };
    } else if (metric == CurveMetric.pace &&
        model?.criticalSpeed != null &&
        (settings?.thresholdPace ?? 0) > 0) {
      final pace = settings!.thresholdPace!;
      gap = {
        'model_pace': formatPace(model!.criticalSpeed!, per: unitMetres),
        'settings_threshold_pace': formatPace(pace, per: unitMetres),
        'per_metres': unitMetres,
        'speed_difference_pct':
            ((model.criticalSpeed! / pace - 1) * 1000).round() / 10,
      };
    }

    return TrainingDataTools._compact({
      'sport': sport.apiType,
      'metric': metric.name,
      'unit': switch (metric) {
        CurveMetric.power => 'W',
        CurveMetric.hr => 'bpm',
        CurveMetric.pace => 'time_s over distance_m; pace per $unitMetres m',
      },
      'periods': [
        for (final period in curves.periods)
          TrainingDataTools._compact({
            'period': period.id,
            'from': period.start,
            'to': period.end,
            'key_points': [
              for (final x in curves.keyPoints) ?period.at(x),
            ].map(point).toList(),
            'model': period.model?.toJson(),
          }),
      ],
      'model_vs_settings': gap,
      'note': note,
    });
  }

  /// One guidance section plus the title of the document it came from.
  static ({String document, GuidanceSection section}) _attributed(
    String document,
    GuidanceSection section,
  ) => (document: document, section: section);

  Future<Map<String, dynamic>> _trainingGuidance(
    Map<String, dynamic> args,
  ) async {
    final topic = (args['topic'] as String?)?.trim() ?? '';

    // Bundled reference first, then every enabled imported document. Either
    // source missing (no asset installed, or no local SQLite on web) just
    // means fewer sections, not an error — the other can still answer.
    final all = <({String document, GuidanceSection section})>[];
    try {
      final document = await _loadTrainingGuidance();
      for (final section in splitGuidanceSections(
        document,
        fallbackTitle: 'training-philosophy',
      )) {
        all.add(_attributed('Training reference', section));
      }
    } catch (caughtError, caughtStack) {
      logCaught('training_data_tools', caughtError, caughtStack);
      // No bundled reference installed — imported documents may cover it.
    }
    try {
      for (final match in await _knowledgeLibrary.enabledSections()) {
        all.add(_attributed(match.document, match.section));
      }
    } catch (caughtError, caughtStack) {
      logCaught('training_data_tools', caughtError, caughtStack);
      // e.g. web: no local SQLite — bundled reference only.
    }

    if (all.isEmpty) {
      return {
        'error':
            'No training reference is available: nothing bundled and no '
            'coaching documents imported. Answer from the data, and mention '
            'that documents can be imported under More → Knowledge '
            'library.',
      };
    }

    Map<String, dynamic> groupedListing(String note) {
      final byDocument = <String, List<String>>{};
      for (final entry in all) {
        (byDocument[entry.document] ??= []).add(entry.section.title);
      }
      return {
        'documents': [
          for (final e in byDocument.entries)
            {'document': e.key, 'sections': e.value},
        ],
        'note': note,
      };
    }

    if (topic.isEmpty) {
      return groupedListing('Call again with a topic to read one of these.');
    }

    // Unicode-aware so German terms ("Schwelle", "Erholung") are searchable,
    // not just ASCII ones.
    final terms = topic
        .toLowerCase()
        .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
        .where((t) => t.length > 2)
        .toList();
    if (terms.isEmpty) {
      return groupedListing(
        'The topic had no searchable words; pick a section by name.',
      );
    }

    final scored =
        all
            .map((entry) => (entry: entry, score: entry.section.score(terms)))
            .where((match) => match.score > 0)
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));

    if (scored.isEmpty) {
      return {
        'topic': topic,
        'matches': <String>[],
        'available_sections': [for (final e in all) e.section.title],
        'note': 'Nothing matched. Pick one of the available sections.',
      };
    }

    return TrainingDataTools._compact({
      'topic': topic,
      'matches': scored
          .take(3)
          .map(
            (match) => {
              'title': match.entry.section.title,
              'text': TrainingDataTools._truncate(
                match.entry.section.body,
                4000,
              ),
              'document': match.entry.document,
            },
          )
          .toList(),
      'more_matches': scored
          .skip(3)
          .take(10)
          .map(
            (match) => {
              'title': match.entry.section.title,
              'document': match.entry.document,
            },
          )
          .toList(),
    });
  }
}
