import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:triiq/data/repositories/activities_repository.dart';
import 'package:triiq/evaluation/activity_route.dart';
import 'package:triiq/evaluation/segment_service.dart';
import 'package:triiq/evaluation/segments.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/activities/activity_segments_card.dart';
import 'package:triiq/screens/statistics/segments_screen.dart';

import '../support/pump_until.dart';
import '../support/segment_fixtures.dart';
import '../support/temp_database.dart';

Widget _app(Widget home, {Brightness brightness = Brightness.light}) =>
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: home,
    );

void main() {
  useTempAppDatabase();

  var offline = false;
  setUp(() => offline = false);

  ActivityRouteRepository routes() => ActivityRouteRepository(
    fetch: (id) async {
      if (offline) throw StateError('offline');
      return road(speed: id == 'fast' ? 4 : 3);
    },
  );
  SegmentService service() => SegmentService(
    routes: routes(),
    run: (tracks) async => detectSegments(tracks),
  );
  Future<void> seed(WidgetTester tester) => tester.runAsync(
    () => ActivitiesRepository().upsertAll([
      activity('slow'),
      activity('fast', day: 2),
    ]),
  );

  testWidgets('lists segments, switches sport and opens the efforts', (
    tester,
  ) async {
    await seed(tester);
    await tester.pumpWidget(
      _app(SegmentsScreen(service: service(), showTiles: false)),
    );
    await pumpUntilFound(tester, find.byKey(const ValueKey('segment-1')));
    expect(find.text('Segment 1'), findsOneWidget);
    expect(find.textContaining('2 efforts'), findsOneWidget);

    await tester.tap(find.text('Ride'));
    await tester.pump();
    expect(find.text('No segments yet'), findsOneWidget);
    await tester.tap(find.text('Run'));
    await tester.pump();

    await tester.tap(find.text('Segment 1'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('segment-effort-1')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    final first = find.byKey(const ValueKey('segment-effort-0'));
    expect(
      find.descendant(of: first, matching: find.text('Activity fast')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: first, matching: find.text('Best')),
      findsOneWidget,
    );
    expect(find.textContaining('behind best'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without activities it asks for a sync', (tester) async {
    await tester.pumpWidget(
      _app(SegmentsScreen(service: service(), showTiles: false)),
    );
    await pumpUntilFound(tester, find.byKey(const ValueKey('status-action')));
    expect(find.text('No segments yet'), findsOneWidget);
  });

  testWidgets('offline offers a retry that then finds them', (tester) async {
    offline = true;
    await seed(tester);
    await tester.pumpWidget(
      _app(SegmentsScreen(service: service(), showTiles: false)),
    );
    final retry = find.byKey(const ValueKey('segments-retry'));
    await pumpUntilFound(tester, retry);
    expect(
      find.textContaining('2 tracks could not be loaded.'),
      findsOneWidget,
    );
    offline = false;
    await tester.tap(retry);
    await pumpUntilFound(tester, find.byKey(const ValueKey('segment-1')));
    expect(retry, findsNothing);
  });

  testWidgets('holds at 360 dp, 2x text, in the dark', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await seed(tester);
    await tester.pumpWidget(
      _app(
        SegmentsScreen(service: service(), showTiles: false),
        brightness: Brightness.dark,
      ),
    );
    await pumpUntilFound(tester, find.text('Segment 1'));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Segment 1'));
    await tester.tap(find.text('Segment 1'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('segment-effort-1')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the activity card shows its place, or nothing', (tester) async {
    await seed(tester);
    // The other activity's track is already on the device.
    await tester.runAsync(() => routes().load('fast'));
    Widget card(String id) => _app(
      Scaffold(
        body: ActivitySegmentsCard(
          key: ValueKey(id),
          activity: activity(id),
          service: service(),
          routes: routes(),
          showTiles: false,
        ),
      ),
    );
    await tester.pumpWidget(card('slow'));
    await pumpUntilFound(tester, find.byKey(const ValueKey('segments-card')));
    expect(find.textContaining('Rank 2 of 2'), findsOneWidget);

    offline = true;
    await tester.pumpWidget(card('unknown'));
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(() => ioDelay(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(find.byKey(const ValueKey('segments-card')), findsNothing);
  });
}
