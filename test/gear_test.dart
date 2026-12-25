import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triiq/client/intervalls/intervalls_client.dart'
    show IntervallsClient;
import 'package:triiq/data/gear.dart';
import 'package:triiq/data/gear_service.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/gear/gear_screen.dart';

import 'support/pump_until.dart';

const _gear = [
  {
    'id': 'b1',
    'name': 'Road bike',
    'type': 'Bike',
    'distance': 8420000,
    'component_ids': ['c1'],
  },
  {
    'id': 'c1',
    'name': 'Chain',
    'type': 'Chain',
    'reminders': [
      {
        'id': 7,
        'name': 'Replace',
        'distance': 3000000,
        'distance_used': 3120000,
      },
    ],
  },
  // A type the generated client doesn't know.
  {'id': 'x', 'name': 'Old thing', 'type': 'Unicycle', 'retired': '2026-01-01'},
];

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool offline = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(options.method == 'GET' ? _gear : {}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Adapter adapter;
  late GearService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    adapter = _Adapter();
    final client = IntervallsClient();
    client.dio.httpClientAdapter = adapter;
    service = GearService(client: client, athleteId: 'i1');
  });

  test('the limit closest to being reached decides', () {
    final r = GearReminder.fromJson({
      'id': 1,
      'distance': 1000000,
      'distance_used': 100000,
      'days': 100,
      'days_used': 85,
    })!;
    expect(r.unit, ReminderUnit.days);
    expect(r.statusAt(DateTime(2026)), ReminderStatus.soon);
  });

  test('a snoozed reminder stays quiet', () {
    final r = GearReminder.fromJson({
      'id': 1,
      'days': 10,
      'days_used': 11,
      'snoozed_until': '2026-05-08',
    })!;
    expect(r.statusAt(DateTime(2026, 5, 1)), ReminderStatus.ok);
    expect(r.statusAt(DateTime(2026, 5, 9)), ReminderStatus.due);
  });

  test('the last answer is kept for this account only', () async {
    final gear = await service.refresh();
    expect(dueReminders(gear, DateTime(2026)).single.gear.name, 'Chain');
    expect(await service.cached(), hasLength(3));
    final other = GearService(athleteId: 'i2');
    expect(await other.cached(), isEmpty);
  });

  test('mark done resets the reminder', () async {
    final chain = (await service.refresh())[1];
    await service.markDone(chain, chain.reminders.single);
    final put = adapter.requests.last;
    expect(put.method, 'PUT');
    expect(put.path, '/api/v1/athlete/i1/gear/c1/reminder/7');
    expect(put.queryParameters, {'reset': true, 'snoozeDays': 0});
  });

  testWidgets('lists the bike with its parts, offline from the cache', (
    tester,
  ) async {
    await tester.runAsync(service.refresh);
    adapter.offline = true;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: GearScreen(service: service),
      ),
    );
    await pumpUntilFound(tester, find.textContaining("Couldn't reach"));

    expect(find.text('Road bike'), findsOneWidget);
    expect(find.text('Chain · Replace'), findsOneWidget);
    expect(find.text('Due'), findsOneWidget);
    expect(find.text('3120 of 3000 km'), findsOneWidget);
    expect(find.text('Chain'), findsNothing);
  });
}
