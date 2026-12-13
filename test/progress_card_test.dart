import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:triiq/data/db/app_database.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/data/repositories/activities_repository.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/today/progress_card.dart';
import 'package:triiq/util/clock.dart';

LocalActivity _a(
  String id,
  String date,
  String type, {
  double distance = 10000,
  int seconds = 3600,
  double? gain,
}) => LocalActivity(
  id: id,
  date: date,
  type: type,
  name: id,
  movingTime: seconds,
  distance: distance,
  trainingLoad: 50,
  raw: {'total_elevation_gain': ?gain},
  syncedAt: DateTime(2026, 12, 2),
);

void main() {
  // Wednesday 2 Dec 2026: the week runs Mon 30 Nov .. Sun 6 Dec.
  final today = DateTime(2026, 12, 2, 10);

  group('weeklyProgress', () {
    final acts = [
      _a('r1', '2026-12-01', 'Ride', distance: 50000, gain: 400),
      _a('r2', '2026-11-25', 'Ride', distance: 30000, gain: 100),
      _a('u1', '2026-12-02', 'Run', distance: 8000, seconds: 2400),
      _a('old', '2026-01-05', 'Ride'),
    ];

    test('twelve weeks, oldest first, the last holding today', () {
      final w = weeklyProgress(acts, today);
      expect(w, hasLength(12));
      expect(w.last.start, DateTime(2026, 11, 30));
      expect(w.first.start, DateTime(2026, 9, 14));
    });

    test('sums distance, elevation and time per week', () {
      final w = weeklyProgress(acts, today);
      expect(w.last.meters, 58000);
      expect(w.last.elevation, 400);
      expect(w.last.seconds, 3600 + 2400);
      expect(w[10].meters, 30000); // week of 23 Nov
    });

    test('a sport filter keeps one family', () {
      final w = weeklyProgress(acts, today, sport: ProgressSport.run);
      expect(w.last.meters, 8000);
      expect(w[10].meters, 0);
    });
  });

  group('ProgressCard', () {
    late Directory dir;
    late AppDatabase db;
    setUp(() async {
      debugSetClock(() => today);
      dir = await Directory.systemTemp.createTemp('triiq_progress');
      db = AppDatabase.atPath(p.join(dir.path, 'triiq.db'));
    });
    tearDown(() async {
      debugSetClock(null);
      await db.close();
      await dir.delete(recursive: true);
    });

    testWidgets('shows the current week and switches sport', (tester) async {
      final repo = ActivitiesRepository(database: db);
      await tester.runAsync(
        () => repo.upsertAll([
          _a('r1', '2026-12-01', 'Ride', distance: 50000, gain: 400),
          _a('u1', '2026-12-02', 'Run', distance: 8000, seconds: 2400),
        ]),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ProgressCard(repository: repo)),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      String text(String key) =>
          (tester.widget(find.byKey(ValueKey(key))) as Text).data!;
      expect(text('progress-distance'), '58.0 km');
      expect(text('progress-elevation'), '400 m');
      expect(text('progress-time'), '1h 40min');

      await tester.tap(find.byKey(const ValueKey('progress-run')));
      await tester.pump();
      expect(text('progress-distance'), '8.0 km');
      expect(text('progress-time'), '40min');
    });

    testWidgets('tapping the chart selects an earlier week', (tester) async {
      final repo = ActivitiesRepository(database: db);
      await tester.runAsync(
        () => repo.upsertAll([
          _a('r1', '2026-12-01', 'Ride', distance: 50000),
          _a('r2', '2026-11-25', 'Ride', distance: 30000),
        ]),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ProgressCard(repository: repo)),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      final chart = find.byKey(const ValueKey('progress-chart'));
      final box = tester.getRect(chart);
      // The second-to-last of twelve points.
      await tester.tapAt(Offset(box.left + box.width * 10 / 11, box.center.dy));
      await tester.pump();
      expect(
        (tester.widget(find.byKey(const ValueKey('progress-distance'))) as Text)
            .data,
        '30.0 km',
      );
    });

    testWidgets('no activities: no card', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ProgressCard(repository: ActivitiesRepository(database: db)),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('progress-card')), findsNothing);
    });
  });
}
