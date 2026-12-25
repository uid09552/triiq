import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../client/intervalls/intervalls_client.dart' show IntervallsClient;
import '../diagnostics/error_log.dart';
import 'gear.dart';
import 'intervals_session.dart';

/// Reads the athlete's gear from Intervals.icu and keeps the last answer for
/// offline use.
class GearService {
  GearService({
    IntervalsSession? session,
    IntervallsClient? client,
    String? athleteId,
  }) : _session = session ?? IntervalsSession.instance,
       _clientOverride = client,
       _athleteOverride = athleteId;

  final IntervalsSession _session;
  final IntervallsClient? _clientOverride;
  final String? _athleteOverride;

  static const cacheKey = 'gear.cache';

  /// What the generated client's auth interceptors look for on a request.
  static const _auth = <String, dynamic>{
    'secure': <Map<String, String>>[
      {'type': 'http', 'scheme': 'basic', 'name': 'APIKey'},
      {'type': 'http', 'scheme': 'bearer', 'name': 'AccessToken'},
    ],
  };

  IntervallsClient? get _client => _clientOverride ?? _session.client;
  String? get _athlete => _athleteOverride ?? _session.athleteId;

  bool get isConnected => _client != null && _athlete != null;

  /// The last synced gear; empty when it belongs to another account.
  Future<List<Gear>> cached() async {
    try {
      final stored = (await SharedPreferences.getInstance()).getString(
        cacheKey,
      );
      if (stored == null) return const [];
      final json = jsonDecode(stored) as Map<String, dynamic>;
      final athlete =
          _athleteOverride ?? await IntervalsSession.lastKnownAthleteId();
      if (json['athlete'] != athlete) return const [];
      return _parse(json['gear'] as List);
    } catch (error, stack) {
      logCaught('gear_service', error, stack);
      return const [];
    }
  }

  /// Fetches the gear and caches it. Throws when offline or refused.
  Future<List<Gear>> refresh() async {
    final (client, athlete) = _connection();
    final response = await client.dio.get<List<dynamic>>(
      '/api/v1/athlete/$athlete/gear',
      options: Options(extra: _auth),
    );
    final json = response.data ?? const [];
    await (await SharedPreferences.getInstance()).setString(
      cacheKey,
      jsonEncode({'athlete': athlete, 'gear': json}),
    );
    return _parse(json);
  }

  /// Starts the reminder's count again: the service was done.
  Future<void> markDone(Gear gear, GearReminder reminder) =>
      _update(gear, reminder, reset: true, snoozeDays: 0);

  Future<void> snooze(Gear gear, GearReminder reminder, {int days = 7}) =>
      _update(gear, reminder, reset: false, snoozeDays: days);

  Future<void> _update(
    Gear gear,
    GearReminder reminder, {
    required bool reset,
    required int snoozeDays,
  }) async {
    final (client, athlete) = _connection();
    await client.dio.put<dynamic>(
      '/api/v1/athlete/$athlete/gear/${gear.id}/reminder/${reminder.id}',
      queryParameters: {'reset': reset, 'snoozeDays': snoozeDays},
      data: reminder.raw,
      options: Options(contentType: Headers.jsonContentType, extra: _auth),
    );
  }

  (IntervallsClient, String) _connection() {
    final client = _client;
    final athlete = _athlete;
    if (client == null || athlete == null) {
      throw StateError('Not connected to Intervals.icu');
    }
    return (client, athlete);
  }

  static List<Gear> _parse(List<dynamic> json) => [
    for (final g in json)
      if (g is Map<String, dynamic>) ?Gear.fromJson(g),
  ];
}
