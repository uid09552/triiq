import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/data/models/local_event.dart';
import 'package:triiq/data/repositories/activities_repository.dart';
import 'package:triiq/evaluation/readiness.dart';
import 'package:triiq/evaluation/readiness_service.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/calendar/calendar_data.dart';
import 'package:triiq/screens/calendar/day_section.dart';
import 'package:triiq/screens/today/planned_session_card.dart';
import 'package:triiq/screens/today/progress_card.dart';
import 'package:triiq/screens/today/today_hero_card.dart';
import 'package:triiq/screens/today/week_ribbon.dart';
import 'package:triiq/theme/app_theme.dart';
import 'package:triiq/util/clock.dart';

import '../support/pump_until.dart';

/// Pixel snapshots of the Home, day and planned-session views (#159), in
/// light and dark, at the default and a large text scale, with the app's
/// bundled fonts. A layout overflow fails the test as well.
///
/// Real fonts rasterise differently per platform, so these run on Linux only
/// (as CI does).
///
/// Refresh after an intended change (on Linux with CI's Flutter version):
/// `flutter test --update-goldens test/goldens`
// Wednesday 4 Nov 2026.
final _now = DateTime(2026, 11, 4, 10);

LocalEvent _planned(
  String id,
  String date,
  String type,
  String name, {
  String? description,
}) => LocalEvent(
  id: id,
  date: date,
  category: 'WORKOUT',
  type: type,
  name: name,
  description: description,
  plannedLoad: 62,
  plannedTime: 65 * 60,
  plannedDistance: null,
  indoor: false,
  raw: const {},
  syncedAt: _now,
);

LocalActivity _done(String id, String date, String type) => LocalActivity(
  id: id,
  date: date,
  type: type,
  name: 'Morning $type',
  movingTime: 3600,
  distance: 30000,
  trainingLoad: 70,
  raw: const {},
  syncedAt: _now,
);

final _events = [
  _planned('1', '2026-11-04', 'Ride', 'Sweet spot'),
  _planned('2', '2026-11-05', 'Swim', 'Technique swim'),
  _planned('3', '2026-11-03', 'Run', 'Missed run'),
];

final _activities = [
  _done('a1', '2026-11-02', 'Run'),
  _done('a2', '2026-11-04', 'Swim'),
];

final _views = <String, ({double height, Widget Function() build})>{
  'week_ribbon': (
    height: 160,
    build: () =>
        WeekRibbon(today: _now, activities: _activities, events: _events),
  ),
  'day_detail': (
    height: 640,
    build: () => DaySection(
      date: _now,
      today: _now,
      onDayActions: (_) {},
      data: CalendarData(
        eventsByDate: {
          '2026-11-04': [_events.first],
        },
        activitiesByDate: {
          '2026-11-04': [_activities.last],
        },
      ),
    ),
  ),
  'hero_card': (
    height: 960,
    build: () => TodayHeroCard(
      date: _now,
      connected: true,
      loading: false,
      readiness: const ReadinessReport(
        Readiness(
          level: ReadinessLevel.caution,
          signals: [],
          dataState: ReadinessDataState.complete,
        ),
        [],
      ),
      todaysPlan: [_events.first],
      activities: const [],
      tomorrowsPlan: [_events[1]],
      onRefresh: () {},
      onTrainNow: () {},
      onFeel: () {},
      onCustomize: () {},
      onOpenPlanned: (_) {},
      onOpenActivity: (_) {},
      onAskTrainer: () {},
      onOpenTomorrow: () {},
    ),
  ),
  'progress_card': (height: 720, build: () => const ProgressCard()),
  'planned_session': (
    height: 640,
    build: () => PlannedSessionCard(
      event: _planned(
        '9',
        '2026-11-04',
        'Ride',
        'Sweet spot 3 x 10',
        description:
            'Warmup\n- 10m 55%\n\nMain set 3x\n- 10m 90%\n- 4m 55%\n\n'
            'Cooldown\n- 8m 50%',
      ),
    ),
  ),
};

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final (family, files) in [
      ('DMSans', ['DMSans-400', 'DMSans-500', 'DMSans-700']),
      ('JetBrainsMono', ['JetBrainsMono-400']),
    ]) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
      }
      await loader.load();
    }
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugSetClock(() => _now);
  });
  tearDown(() => debugSetClock(null));

  for (final MapEntry(key: name, value: view) in _views.entries) {
    for (final brightness in Brightness.values) {
      for (final scale in const [1.0, 2.0]) {
        final file =
            '${name}_${brightness.name}${scale == 1.0 ? '' : '_large'}.png';
        testWidgets(file, (tester) async {
          if (name == 'progress_card') {
            await tester.runAsync(
              () => ActivitiesRepository().upsertAll([
                ..._activities,
                _done('old', '2026-10-20', 'Ride'),
              ]),
            );
          }
          tester.view.physicalSize = Size(360, view.height * scale);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildAppTheme(brightness),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: const Locale('en'),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: view.build(),
                ),
              ),
            ),
          );
          if (name == 'progress_card') {
            await pumpUntilFound(tester, find.byType(Card));
          }
          await tester.pumpAndSettle();
          await expectLater(find.byType(Scaffold), matchesGoldenFile(file));
        }, skip: !Platform.isLinux);
      }
    }
  }
}
