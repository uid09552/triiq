import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/data/models/local_event.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/calendar/calendar_data.dart';
import 'package:triiq/screens/calendar/day_section.dart';

LocalEvent planned(
  String name,
  String type, {
  int? load = 60,
  int? secs = 3600,
}) => LocalEvent(
  id: name,
  date: '2026-11-04',
  category: 'WORKOUT',
  type: type,
  name: name,
  description: null,
  plannedLoad: load,
  plannedTime: secs,
  plannedDistance: null,
  indoor: false,
  raw: const {},
  syncedAt: DateTime(2026),
);

LocalActivity done(String type, {int load = 40, int secs = 2400}) =>
    LocalActivity(
      id: '$type$load',
      date: '2026-11-04',
      type: type,
      name: 'Morning $type',
      movingTime: secs,
      distance: null,
      trainingLoad: load,
      raw: const {},
      syncedAt: DateTime(2026),
    );

Widget section(
  DateTime today, {
  List<LocalEvent> events = const [],
  List<LocalActivity> activities = const [],
}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: Scaffold(
    body: SingleChildScrollView(
      child: DaySection(
        date: DateTime(2026, 11, 4),
        today: today,
        onDayActions: (_) {},
        data: CalendarData(
          eventsByDate: {'2026-11-04': events},
          activitiesByDate: {'2026-11-04': activities},
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('day header with Today and done vs planned load', (t) async {
    await t.pumpWidget(
      section(
        DateTime(2026, 11, 4),
        events: [
          planned('Easy run', 'Run', load: 80),
          planned('Strength', 'WeightTraining', load: 20),
        ],
        activities: [done('Run', load: 55)],
      ),
    );
    expect(find.text('Wednesday'), findsOneWidget);
    expect(find.text('November 4'), findsOneWidget);
    expect(find.byKey(const ValueKey('day-today-pill')), findsOneWidget);
    expect(find.text('55 / 100 TSS'), findsOneWidget);
  });

  testWidgets(
    'a planned run covered by a completed run gets a check; strength does not',
    (t) async {
      await t.pumpWidget(
        section(
          DateTime(2026, 11, 10),
          events: [
            planned('Easy run', 'Run'),
            planned('Strength', 'WeightTraining'),
          ],
          activities: [done('Run')],
        ),
      );
      expect(find.byKey(const ValueKey('day-today-pill')), findsNothing);
      expect(find.byKey(const ValueKey('planned-done')), findsOneWidget);
      expect(find.byKey(const ValueKey('done-badge')), findsOneWidget);
      // Only planned cards carry the tag.
      expect(find.text('Planned'), findsNWidgets(2));
    },
  );

  testWidgets('cards show duration and load', (t) async {
    await t.pumpWidget(
      section(
        DateTime(2026, 11, 10),
        events: [planned('Tempo', 'Ride', load: 70, secs: 5400)],
        activities: [done('Run', load: 42, secs: 2700)],
      ),
    );
    expect(find.text('1h 30m'), findsOneWidget);
    expect(find.text('70'), findsOneWidget);
    expect(find.text('45m'), findsOneWidget);
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('an empty day is a single quiet line', (t) async {
    await t.pumpWidget(section(DateTime(2026, 11, 10)));
    expect(find.text('Nothing planned or logged this day.'), findsOneWidget);
    expect(find.byKey(const ValueKey('day-load-2026-11-04')), findsNothing);
  });

  testWidgets('a completed run offers Compare with…; a swim does not', (
    t,
  ) async {
    await t.pumpWidget(
      section(
        DateTime(2026, 11, 10),
        activities: [done('Run', load: 33), done('Swim', load: 20)],
      ),
    );

    await t.tap(find.byKey(const ValueKey('card-menu-Swim20')));
    await t.pumpAndSettle();
    expect(find.text('Compare with…'), findsNothing);
    await t.tapAt(const Offset(5, 5));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const ValueKey('card-menu-Run33')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('compare-Run33')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    // Opens the compare screen with the run already chosen as the first.
    expect(find.text('Compare'), findsOneWidget);
    expect(find.byKey(const ValueKey('pick-first')), findsOneWidget);
  });
}
