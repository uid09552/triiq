/// Bikes, shoes and their service reminders, as Intervals.icu keeps them.
///
/// Parsed by hand from the raw JSON: the athlete's gear types are an open
/// list, and one the generated client doesn't know would fail the whole
/// response.
class Gear {
  const Gear({
    required this.id,
    required this.name,
    required this.type,
    required this.retired,
    required this.componentIds,
    required this.reminders,
    this.distance,
  });

  final String id;
  final String name;
  final String type;
  final bool retired;
  final List<String> componentIds;
  final List<GearReminder> reminders;

  /// Metres.
  final double? distance;

  static Gear? fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    if (id == null) return null;
    return Gear(
      id: id,
      name: json['name'] as String? ?? id,
      type: json['type'] as String? ?? '',
      retired: json['retired'] != null,
      componentIds: [
        for (final c in json['component_ids'] as List? ?? const []) '$c',
      ],
      reminders: [
        for (final r in json['reminders'] as List? ?? const [])
          if (r is Map<String, dynamic>) ?GearReminder.fromJson(r),
      ],
      distance: (json['distance'] as num?)?.toDouble(),
    );
  }
}

enum ReminderUnit { distance, hours, activities, days }

enum ReminderStatus { ok, soon, due }

class GearReminder {
  const GearReminder({
    required this.id,
    required this.name,
    required this.raw,
    this.unit,
    this.used = 0,
    this.limit = 0,
    this.snoozedUntil,
  });

  final int id;
  final String name;

  /// As received, to send back on an update.
  final Map<String, dynamic> raw;

  /// The limit closest to being reached; `null` when none is set.
  final ReminderUnit? unit;

  /// In km, hours, activities or days, by [unit].
  final double used;
  final double limit;
  final DateTime? snoozedUntil;

  double get ratio => limit > 0 ? used / limit : 0;

  ReminderStatus statusAt(DateTime now) {
    if (snoozedUntil?.isAfter(now) ?? false) return ReminderStatus.ok;
    if (ratio >= 1) return ReminderStatus.due;
    return ratio >= 0.8 ? ReminderStatus.soon : ReminderStatus.ok;
  }

  static GearReminder? fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt();
    if (id == null) return null;
    double of(String key) => (json[key] as num?)?.toDouble() ?? 0;
    ReminderUnit? unit;
    var used = 0.0, limit = 0.0;
    for (final (u, limitKey, usedKey, scale) in const [
      (ReminderUnit.distance, 'distance', 'distance_used', 1000.0),
      (ReminderUnit.hours, 'time', 'time_used', 3600.0),
      (ReminderUnit.activities, 'activities', 'activities_used', 1.0),
      (ReminderUnit.days, 'days', 'days_used', 1.0),
    ]) {
      final l = of(limitKey) / scale;
      if (l <= 0) continue;
      final v = of(usedKey) / scale;
      if (unit == null || v / l > used / limit) {
        (unit, used, limit) = (u, v, l);
      }
    }
    return GearReminder(
      id: id,
      name: json['name'] as String? ?? '',
      raw: json,
      unit: unit,
      used: used,
      limit: limit,
      snoozedUntil: DateTime.tryParse(json['snoozed_until'] as String? ?? ''),
    );
  }
}

/// A reminder that is due, with the gear it is on.
typedef DueReminder = ({Gear gear, GearReminder reminder});

List<DueReminder> dueReminders(List<Gear> gear, DateTime now) => [
  for (final g in gear)
    if (!g.retired)
      for (final r in g.reminders)
        if (r.statusAt(now) == ReminderStatus.due) (gear: g, reminder: r),
];
