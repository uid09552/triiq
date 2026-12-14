part of 'training_data_tools.dart';

/// A validated date range, or the reason it isn't one.
class _Range {
  const _Range(this.start, this.end) : error = null;
  const _Range.invalid(this.error) : start = '', end = '';

  final String start;
  final String end;
  final String? error;
}

/// One week or month of aggregated training.
class _Bucket {
  _Bucket(this.key);

  final String key;
  String? end;

  int load = 0;
  int plannedLoad = 0;
  int sessions = 0;
  int movingTime = 0;
  double distance = 0;
  int lowSeconds = 0;
  int moderateSeconds = 0;
  int highSeconds = 0;
  int sessionsWithoutZones = 0;

  final Map<String, _SportTotals> bySport = {};

  double? ctlStart;
  double? ctlEnd;
  double? atlEnd;

  void add(
    LocalActivity activity,
    IntensitySplit? Function(Map<String, dynamic> raw) intensityOf,
  ) {
    sessions++;
    load += activity.trainingLoad ?? 0;
    movingTime += activity.movingTime ?? 0;
    distance += activity.distance ?? 0;

    final sport = bySport.putIfAbsent(
      activity.type ?? 'Other',
      _SportTotals.new,
    );
    sport.sessions++;
    sport.load += activity.trainingLoad ?? 0;
    sport.movingTime += activity.movingTime ?? 0;
    sport.distance += activity.distance ?? 0;

    final intensity = intensityOf(activity.raw);
    if (intensity == null) {
      sessionsWithoutZones++;
    } else {
      lowSeconds += intensity.low;
      moderateSeconds += intensity.moderate;
      highSeconds += intensity.high;
    }
  }

  void addWellness(LocalWellness record) {
    ctlStart ??= record.ctl;
    if (record.ctl != null) ctlEnd = record.ctl;
    if (record.atl != null) atlEnd = record.atl;
  }

  Map<String, dynamic> toJson() {
    final classified = lowSeconds + moderateSeconds + highSeconds;
    final ctl = ctlEnd;
    final atl = atlEnd;
    final startCtl = ctlStart;
    return TrainingDataTools._compact({
      'start_date': key,
      'end_date': end,
      'completed_load': load,
      'planned_load': plannedLoad,
      'sessions': sessions,
      'moving_time_s': movingTime,
      'distance_m': TrainingDataTools._round(distance),
      'by_sport': {
        for (final entry in bySport.entries) entry.key: entry.value.toJson(),
      },
      'intensity_s': classified == 0
          ? null
          : {
              'low': lowSeconds,
              'moderate': moderateSeconds,
              'high': highSeconds,
              'low_percent': ((lowSeconds / classified) * 100).round(),
              'sessions_without_zone_data': sessionsWithoutZones,
            },
      if (classified == 0 && sessions > 0)
        'intensity_note':
            'No session in this bucket had zone times, so the intensity '
            'distribution cannot be checked.',
      'ctl_start': TrainingDataTools._round(startCtl),
      'ctl_end': TrainingDataTools._round(ctl),
      'atl_end': TrainingDataTools._round(atl),
      'tsb_end': ctl != null && atl != null
          ? TrainingDataTools._round(ctl - atl)
          : null,
      'ctl_change': startCtl != null && ctl != null
          ? TrainingDataTools._round(ctl - startCtl)
          : null,
    });
  }
}

class _SportTotals {
  int sessions = 0;
  int load = 0;
  int movingTime = 0;
  double distance = 0;

  Map<String, dynamic> toJson() => {
    'sessions': sessions,
    'load': load,
    'moving_time_s': movingTime,
    'distance_m': TrainingDataTools._round(distance),
  };
}
