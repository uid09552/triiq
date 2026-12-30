import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/data/models/local_event.dart';
import 'package:triiq/data/pending_deletes.dart';
import 'package:triiq/evaluation/readiness.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/calendar/calendar_data.dart';
import 'package:triiq/screens/calendar/calendar_level.dart';
import 'package:triiq/screens/calendar/calendar_moves.dart';
import 'package:triiq/screens/calendar/calendar_screen.dart';
import 'package:triiq/screens/calendar/monthly_calendar_view.dart';
import 'package:triiq/screens/calendar/week_brake_physics.dart';

final today = DateTime(2026, 11, 13, 9); // Friday, ISO week 46

LocalEvent workout(
  String id,
  String date, {
  String name = 'Easy run',
  String type = 'Run',
  int load = 50,
  int secs = 3600,
  int? planSession,
}) => LocalEvent(
  id: id,
  date: date,
  category: 'WORKOUT',
  type: type,
  name: name,
  description: null,
  plannedLoad: load,
  plannedTime: secs,
  plannedDistance: null,
  indoor: false,
  raw: {LocalEvent.planSessionKey: ?planSession},
  syncedAt: DateTime(2026),
);

LocalActivity activity(
  String id,
  String date, {
  String type = 'Run',
  int load = 50,
  int secs = 3600,
}) => LocalActivity(
  id: id,
  date: date,
  type: type,
  name: 'Morning $type',
  movingTime: secs,
  distance: null,
  trainingLoad: load,
  raw: const {},
  syncedAt: DateTime(2026),
);

class FakeLoader extends CalendarLoader {
  FakeLoader(this.events, {this.activities = const []});

  final List<LocalEvent> events;
  final List<LocalActivity> activities;

  @override
  Future<void> sync(DateTime a, DateTime b, CalendarFreshness f) async {}

  @override
  Future<CalendarData> read(DateTime oldest, DateTime newest) async {
    final e = <String, List<LocalEvent>>{};
    for (final x in events) {
      e.putIfAbsent(x.date, () => []).add(x);
    }
    final a = <String, List<LocalActivity>>{};
    for (final x in activities) {
      a.putIfAbsent(x.date, () => []).add(x);
    }
    return CalendarData(eventsByDate: e, activitiesByDate: a);
  }
}

class FakeMover extends CalendarMover {
  FakeMover() : super(clock: () => today);

  final moves = <(String, String, DateTime)>[];

  @override
  Future<void> move(LocalEvent event, DateTime target) async =>
      moves.add((event.id, event.date, target));
}

Widget app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('en'),
  home: Scaffold(body: child),
);

Future<void> pumpCalendar(
  WidgetTester t, {
  List<LocalEvent> events = const [],
  List<LocalActivity> activities = const [],
  FakeMover? mover,
}) async {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.7; // 400 x 889 dp
  addTearDown(t.view.reset);
  await t.pumpWidget(
    app(
      CalendarScreen(
        loader: FakeLoader(events, activities: activities),
        mover: mover ?? FakeMover(),
        today: () => today,
      ),
    ),
  );
  await t.pumpAndSettle();
}

String title(WidgetTester t) =>
    t.widget<Text>(find.byKey(const ValueKey('calendar-title'))).data!;

/// Opens the title dropdown and switches to the [level] view.
Future<void> switchTo(WidgetTester t, String level) async {
  await t.tap(find.byKey(const ValueKey('calendar-title')));
  await t.pumpAndSettle();
  await t.tap(find.byKey(ValueKey('level-$level')));
  await t.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('week by default; the dropdown switches view and week', (
    t,
  ) async {
    await pumpCalendar(t);
    expect(title(t), 'November 2026');
    expect(find.byKey(const ValueKey('week-strip')), findsOneWidget);

    await t.tap(find.byKey(const ValueKey('calendar-title')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('picker-week-2026-11-23')));
    await t.pumpAndSettle();
    // The same weekday, two weeks on.
    expect(
      find.byKey(const ValueKey('day-section-2026-11-27')),
      findsOneWidget,
    );

    await switchTo(t, 'year');
    expect(title(t), '2026');
    await t.tap(find.byKey(const ValueKey('year-month-3')));
    await t.pumpAndSettle();
    expect(title(t), 'March 2026');

    // The week-number column opens the week.
    await t.tap(find.byKey(const ValueKey('week-number-2026-03-02')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('week-summary')), findsWidgets);
    expect(find.byKey(const ValueKey('strip-day-2026-03-02')), findsOneWidget);

    // The view and date are remembered.
    await t.tap(find.byKey(const ValueKey('strip-day-2026-03-04')));
    await t.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(CalendarPrefs.levelKey), 'week');
    expect(prefs.getString(CalendarPrefs.dateKey), '2026-03-04');
  });

  testWidgets('month lists the tapped day below the grid', (t) async {
    await pumpCalendar(t, events: [workout('5', '2026-11-18')]);
    await switchTo(t, 'month');
    await t.tap(find.byKey(const ValueKey('day-cell-2026-11-18')));
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('day-section-2026-11-18')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('session-5')), findsOneWidget);
  });

  testWidgets('a visible + opens the day actions in every view', (t) async {
    await pumpCalendar(t);
    for (final level in ['week', 'month', 'year']) {
      await switchTo(t, level);
      await t.tap(find.byKey(const ValueKey('calendar-add')));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget, reason: level);
      await t.tapAt(const Offset(5, 5));
      await t.pumpAndSettle();
    }
  });

  testWidgets('reopens on the remembered view and date', (t) async {
    SharedPreferences.setMockInitialValues({
      CalendarPrefs.levelKey: 'day', // the old day view is now the week
      CalendarPrefs.dateKey: '2026-12-02',
    });
    await pumpCalendar(t);
    expect(title(t), 'December 2026');
    expect(
      find.byKey(const ValueKey('day-section-2026-12-02')),
      findsOneWidget,
    );
  });

  testWidgets('swiping sideways changes the period', (t) async {
    await pumpCalendar(t);
    await t.fling(
      find.byKey(const ValueKey('week-strip')),
      const Offset(-300, 0),
      1000,
    );
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('strip-day-2026-11-20')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('calendar-today')));
    await t.pumpAndSettle();

    await switchTo(t, 'month');
    final area = find.byKey(const ValueKey('day-cell-2026-11-18'));
    await t.fling(area, const Offset(-300, 0), 1000);
    await t.pumpAndSettle();
    expect(title(t), 'December 2026');
    await t.fling(
      find.byKey(const ValueKey('day-cell-2026-12-16')),
      const Offset(300, 0),
      1000,
    );
    await t.pumpAndSettle();
    await t.fling(
      find.byKey(const ValueKey('day-cell-2026-11-18')),
      const Offset(300, 0),
      1000,
    );
    await t.pumpAndSettle();
    expect(title(t), 'October 2026');
  });

  testWidgets('drag a planned session to another day: rule warning and undo', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({
      CalendarPrefs.levelKey: 'week',
      CalendarPrefs.dateKey: '2026-11-13',
    });
    final mover = FakeMover();
    await pumpCalendar(
      t,
      mover: mover,
      events: [
        workout('101', '2026-11-13', name: 'VO2 intervals'),
        workout('102', '2026-11-15', name: 'Threshold run'),
      ],
    );

    final source = find.byKey(const ValueKey('session-101'));
    final target = find.byKey(const ValueKey('day-header-2026-11-14'));
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    final gesture = await t.startGesture(t.getCenter(source));
    await t.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    await gesture.moveTo(t.getCenter(target));
    await t.pump();
    expect(find.byKey(const ValueKey('drop-preview')), findsOneWidget);
    await gesture.up();
    await t.pumpAndSettle();

    expect(mover.moves, [('101', '2026-11-13', DateTime(2026, 11, 14))]);
    expect(find.textContaining('two hard days in a row'), findsOneWidget);

    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(mover.moves.last, ('101', '2026-11-14', DateTime(2026, 11, 13)));
  });

  testWidgets('a past session cannot be dragged and says why', (t) async {
    SharedPreferences.setMockInitialValues({
      CalendarPrefs.levelKey: 'week',
      CalendarPrefs.dateKey: '2026-11-11',
    });
    final mover = FakeMover();
    await pumpCalendar(t, mover: mover, events: [workout('90', '2026-11-11')]);
    await t.longPress(find.byKey(const ValueKey('session-90')));
    await t.pumpAndSettle();
    expect(find.textContaining('past'), findsWidgets);
    expect(mover.moves, isEmpty);
  });

  testWidgets('swipe a planned session left: deleted with undo', (t) async {
    SharedPreferences.setMockInitialValues({
      CalendarPrefs.levelKey: 'week',
      CalendarPrefs.dateKey: '2026-11-14',
    });
    await pumpCalendar(
      t,
      events: [workout('plan:5', '2026-11-14', planSession: 5)],
    );
    final row = find.byKey(const ValueKey('plan-session-5'));
    expect(row, findsOneWidget);

    await t.fling(row, const Offset(-400, 0), 1500);
    await t.pumpAndSettle();
    expect(PendingDeletes.instance.isHidden('plan:5'), isTrue);
    expect(row, findsNothing);
    // Not a period swipe: still on the same day.
    expect(
      find.byKey(const ValueKey('day-section-2026-11-14')),
      findsOneWidget,
    );

    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(PendingDeletes.instance.isHidden('plan:5'), isFalse);
    expect(row, findsOneWidget);
  });

  testWidgets('"Move to…" moves without a gesture', (t) async {
    SharedPreferences.setMockInitialValues({
      CalendarPrefs.levelKey: 'week',
      CalendarPrefs.dateKey: '2026-11-14',
    });
    final mover = FakeMover();
    await pumpCalendar(t, mover: mover, events: [workout('201', '2026-11-14')]);
    await t.tap(find.byKey(const ValueKey('card-menu-201')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('move-201')));
    await t.pumpAndSettle();
    await t.tap(find.text('20'));
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    expect(mover.moves, [('201', '2026-11-14', DateTime(2026, 11, 20))]);
    expect(find.textContaining('moved to'), findsOneWidget);
  });

  testWidgets('day cells show the load fill, readiness dot and badges', (
    t,
  ) async {
    const ready = Readiness(
      level: ReadinessLevel.ready,
      signals: [],
      dataState: ReadinessDataState.complete,
    );
    await t.pumpWidget(
      app(
        SingleChildScrollView(
          child: MonthlyCalendarView(
            month: DateTime(2026, 11, 1),
            selectedDate: DateTime(2026, 11, 13),
            today: () => today,
            eventsByDate: {
              '2026-11-10': [workout('a', '2026-11-10', load: 60)],
              '2026-11-11': [workout('b', '2026-11-11', load: 100)],
              '2026-11-20': [workout('c', '2026-11-20', name: 'VO2 intervals')],
            },
            activitiesByDate: {
              '2026-11-10': [activity('x', '2026-11-10', load: 62)],
              '2026-11-11': [activity('y', '2026-11-11', load: 30)],
              '2026-11-12': [
                activity('z', '2026-11-12', type: 'WeightTraining'),
              ],
            },
            readinessByDate: const {'2026-11-10': ready, '2026-11-25': ready},
            onSelect: (_) {},
          ),
        ),
      ),
    );
    expect(
      find.byKey(const ValueKey('day-fill-done-2026-11-10')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('day-fill-partial-2026-11-11')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('day-fill-empty-2026-11-20')),
      findsOneWidget,
    );
    // Readiness only for days up to today.
    expect(find.byKey(const ValueKey('readiness-dot-ready')), findsOneWidget);
    expect(find.byKey(const ValueKey('badge-key')), findsOneWidget);
    expect(find.byKey(const ValueKey('badge-strength')), findsOneWidget);
    expect(find.byKey(const ValueKey('sport-bar')), findsNWidgets(4));
    // A screen reader hears the day's summary.
    expect(
      find.bySemanticsLabel(RegExp(r'Tuesday, November 10.*60 / 50 TSS')),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'November 10, .*1 planned, 1 done')),
      findsOneWidget,
    );
  });

  for (final dark in [false, true]) {
    testWidgets('every level fits 360 dp at 2x text (dark: $dark)', (t) async {
      t.view.physicalSize = const Size(720, 1480);
      t.view.devicePixelRatio = 2; // 360 x 740 dp
      addTearDown(t.view.reset);
      for (final level in CalendarLevel.values) {
        SharedPreferences.setMockInitialValues({
          CalendarPrefs.levelKey: level.name,
          CalendarPrefs.dateKey: '2026-11-13',
        });
        await t.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('de'),
            theme: ThemeData(
              brightness: dark ? Brightness.dark : Brightness.light,
            ),
            home: MediaQuery.withClampedTextScaling(
              minScaleFactor: 2,
              maxScaleFactor: 2,
              child: Scaffold(
                body: CalendarScreen(
                  key: ValueKey(level),
                  loader: FakeLoader(
                    [
                      workout('1', '2026-11-13', name: 'VO2 intervals'),
                      workout('2', '2026-11-14', type: 'Ride', secs: 7200),
                    ],
                    activities: [activity('a', '2026-11-13')],
                  ),
                  mover: FakeMover(),
                  today: () => today,
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: level.name);
      }
    });
  }

  test('period helpers', () {
    expect(isoWeekNumber(DateTime(2026, 11, 13)), 46);
    expect(isoWeekNumber(DateTime(2027, 1, 1)), 53);
    expect(
      shiftPeriod(CalendarLevel.month, DateTime(2026, 1, 31), 1),
      DateTime(2026, 2, 28),
    );
    expect(calendarRange(CalendarLevel.week, DateTime(2026, 11, 13)), (
      DateTime(2026, 11, 9),
      DateTime(2026, 11, 15),
    ));
  });

  test('move warnings follow the plan placement rules', () {
    final strength = workout(
      's',
      '2026-11-16',
      name: 'Strength',
      type: 'WeightTraining',
    );
    final hard = workout('h', '2026-11-20', name: 'Threshold intervals');
    final w = moveWarnings(hard, DateTime(2026, 11, 17), {
      '2026-11-16': [strength],
    });
    expect(w, [MoveWarning.hardAfterStrength]);
    expect(
      moveWarnings(strength, DateTime(2026, 11, 19), {
        '2026-11-20': [hard],
      }),
      [MoveWarning.strengthBeforeHard],
    );
    expect(
      moveWarnings(workout('e', '2026-11-18'), DateTime(2026, 11, 17), {
        '2026-11-16': [strength],
      }),
      isEmpty,
    );
  });

  testWidgets('newest day on top; scrolling down runs into older weeks', (
    t,
  ) async {
    await pumpCalendar(t);
    double top(String day) =>
        t.getTopLeft(find.byKey(ValueKey('day-section-$day'))).dy;
    // Today (Fri 13) is at the top, the older Thursday below it.
    expect(top('2026-11-13'), lessThan(top('2026-11-12')));

    final list = find.byType(CustomScrollView);
    for (var i = 0; i < 40; i++) {
      await t.drag(list, const Offset(0, -500));
      await t.pumpAndSettle();
    }
    // Months back, with the strip and the title along.
    expect(title(t), isNot('November 2026'));
    expect(find.byKey(const ValueKey('strip-day-2026-11-13')), findsNothing);

    await t.tap(find.byKey(const ValueKey('calendar-today')));
    await t.pumpAndSettle();
    expect(title(t), 'November 2026');
    expect(
      find.byKey(const ValueKey('day-section-2026-11-13')),
      findsOneWidget,
    );

    // Upwards are the days to come.
    for (var i = 0; i < 6; i++) {
      await t.drag(list, const Offset(0, 500));
      await t.pumpAndSettle();
    }
    final prefs = await SharedPreferences.getInstance();
    final shown = DateTime.parse(prefs.getString(CalendarPrefs.dateKey)!);
    expect(shown.isAfter(DateTime(2026, 11, 15)), isTrue, reason: '$shown');
  });

  test('a fling slows where it crosses a week boundary', () {
    ClampingScrollSimulation fling() =>
        ClampingScrollSimulation(position: 0, velocity: 3000);
    final braked = WeekBrakeSimulation(fling(), 0, () => const [200.0]);
    final free = fling();
    var t = 0.0;
    while (braked.x(t) <= 200) {
      t += 0.008;
    }
    expect(braked.dx(t), lessThan(free.dx(t) * 0.5));
    // And it still moves on past the boundary.
    expect(braked.x(t + 0.1), greaterThan(braked.x(t)));
  });

  testWidgets('the strip has one dot per session', (t) async {
    await pumpCalendar(
      t,
      events: [workout('1', '2026-11-13')],
      activities: [activity('a', '2026-11-11', type: 'Swim')],
    );
    for (final day in ['11', '13']) {
      expect(find.byKey(ValueKey('strip-dot-2026-11-$day-0')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('strip-dot-2026-11-12-0')), findsNothing);
  });
}
