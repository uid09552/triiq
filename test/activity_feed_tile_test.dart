import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/evaluation/activity_route.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/calendar/activity_feed_tile.dart';

import 'support/pump_until.dart';

LocalActivity _activity(String type, {double? distance, int? seconds}) =>
    LocalActivity(
      id: 'a-$type',
      date: '2026-12-02',
      type: type,
      name: 'Afternoon $type',
      movingTime: seconds,
      distance: distance,
      trainingLoad: 50,
      raw: const {},
      syncedAt: DateTime(2026, 12, 2),
    );

Future<AppLocalizations> _l10n(WidgetTester tester) async {
  late AppLocalizations l10n;
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          l10n = AppLocalizations.of(context)!;
          return const SizedBox();
        },
      ),
    ),
  );
  return l10n;
}

void main() {
  testWidgets('a run shows distance, pace per km and time', (tester) async {
    final l10n = await _l10n(tester);
    final stats = activityFeedStats(
      _activity('Run', distance: 9250, seconds: 2460),
      l10n,
    );
    expect(stats.map((s) => s.value), ['9.3 km', '4:26 /km', '41m']);
  });

  testWidgets('a ride shows speed instead of pace', (tester) async {
    final l10n = await _l10n(tester);
    final stats = activityFeedStats(
      _activity('Ride', distance: 104270, seconds: 13980),
      l10n,
    );
    expect(stats.map((s) => s.label), [
      l10n.distanceLabel,
      l10n.feedSpeedLabel,
      l10n.durationLabel,
    ]);
    expect(stats[1].value, '26.9 km/h');
  });

  testWidgets('an activity without distance only has its time', (tester) async {
    final l10n = await _l10n(tester);
    final stats = activityFeedStats(
      _activity('WeightTraining', seconds: 1800),
      l10n,
    );
    expect(stats.single.value, '30m');
  });

  Future<void> pumpTile(
    WidgetTester tester,
    LocalActivity activity,
    ActivityRouteRepository routes,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ActivityFeedTile(
            activity: activity,
            routes: routes,
            showTiles: false,
            title: activity.name!,
            subtitle: 'Completed',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('an outdoor run draws its route map', (tester) async {
    final run = _activity('Run', distance: 9250, seconds: 2460);
    final routes = ActivityRouteRepository(
      fetch: (_) async => const ActivityRoute([
        RoutePoint(49.6, 11.0),
        RoutePoint(49.61, 11.01),
      ]),
    );
    await tester.runAsync(() => routes.load(run.id)); // fills the cache
    await pumpTile(tester, run, routes);
    await tester.runAsync(() => ioDelay(const Duration(milliseconds: 50)));
    await tester.pump();

    expect(find.text('Afternoon Run'), findsOneWidget);
    expect(find.text('4:26 /km'), findsOneWidget);
    expect(find.byKey(ValueKey('feed-map-${run.id}')), findsOneWidget);
  });

  testWidgets('no GPS track: no map, figures still there', (tester) async {
    final swim = _activity('Swim', distance: 1500, seconds: 2400);
    await pumpTile(
      tester,
      swim,
      ActivityRouteRepository(fetch: (_) async => const ActivityRoute([])),
    );
    expect(find.byKey(ValueKey('feed-map-${swim.id}')), findsNothing);
    expect(find.text('1.5 km'), findsOneWidget);
  });
}
