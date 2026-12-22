import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/data/models/local_event.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/settings/weekly_targets_settings.dart';
import 'package:triiq/screens/today/today_home_cards.dart';

LocalActivity _done(String id, String date, {String type = 'Swim'}) =>
    LocalActivity(
      id: id,
      date: date,
      type: type,
      name: 'Threshold Swim',
      movingTime: 1140,
      distance: 850,
      trainingLoad: 15,
      raw: {'start_date_local': '${date}T10:15:00', 'icu_intensity': 80},
      syncedAt: DateTime(2026, 11, 4),
    );

LocalEvent _planned(String id, String date) => LocalEvent(
  id: id,
  date: date,
  category: 'WORKOUT',
  type: 'Ride',
  name: 'Z2 Endurance',
  description: null,
  plannedLoad: 15,
  plannedTime: 3600,
  plannedDistance: null,
  indoor: false,
  raw: const {},
  syncedAt: DateTime(2026, 11, 4),
);

// A Wednesday.
final _today = DateTime(2026, 11, 4);

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: Scaffold(body: ListView(children: [child])),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('the week goal falls back to the planned time', () {
    final goal = WeekGoal.from(
      today: _today,
      activities: [_done('a', '2026-11-02', type: 'Ride')],
      events: [_planned('1', '2026-11-02'), _planned('2', '2026-11-05')],
      targets: WeeklyTargetsSettings.forTesting(),
    );
    expect(goal.goalSeconds, 7200);
    expect(goal.doneSeconds, 1140);
    expect((goal.targetDays, goal.doneDays), (2, 1));
    expect(goal.onTrack, isFalse);
  });

  test('weekly targets count only their own sports', () async {
    final targets = WeeklyTargetsSettings.forTesting();
    await targets.setSwimHours(1);
    final goal = WeekGoal.from(
      today: _today,
      activities: [
        _done('a', '2026-11-02'),
        _done('b', '2026-11-03', type: 'Run'),
      ],
      events: const [],
      targets: targets,
    );
    expect(goal.goalSeconds, 3600);
    expect(goal.doneSeconds, 1140);
  });

  testWidgets('the three cards say what they hold', (t) async {
    final opened = <String>[];
    await t.pumpWidget(
      _app(
        Column(
          children: [
            WeekGoalsCard(
              today: _today,
              weekActivities: [_done('a', '2026-11-04')],
              weekEvents: [_planned('1', '2026-11-05')],
              targets: WeeklyTargetsSettings.forTesting(),
            ),
            LatestActivityCard(
              activity: _done('a', '2026-11-04'),
              today: _today,
              todayCount: 1,
              onOpen: () => opened.add('activity'),
            ),
            UpcomingCard(
              events: [_planned('1', '2026-11-05')],
              today: _today,
              onOpen: (e) => opened.add(e.id),
              onOpenCalendar: () {},
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();

    expect(find.text('Weekly goal: 1.0 h'), findsOneWidget);
    expect(find.text('32%'), findsOneWidget);
    expect(find.text('LATEST ACTIVITY · TODAY'), findsOneWidget);
    expect(find.text('19m · 850 m · 15 TSS'), findsOneWidget);
    expect(find.textContaining('Moderate effort'), findsOneWidget);
    expect(find.textContaining('Tomorrow: Z2 Endurance'), findsOneWidget);

    await t.tap(find.text('View analysis & splits'));
    await t.tap(find.byKey(const ValueKey('upcoming-1')));
    expect(opened, ['activity', '1']);
  });
}
