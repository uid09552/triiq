import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/today/weekly_intensity_bar.dart';

LocalActivity act(String id, List<int> hrZones) => LocalActivity(
  id: id,
  date: '2026-12-07',
  type: 'Run',
  name: 'Run',
  distance: null,
  movingTime: hrZones.fold<int>(0, (a, b) => a + b),
  trainingLoad: 50,
  raw: {'id': id, 'icu_hr_zone_times': hrZones},
  syncedAt: DateTime(2026, 12, 7),
);

Future<void> pump(WidgetTester t, List<LocalActivity> week) => t.pumpWidget(
  MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: Scaffold(body: WeeklyIntensityBar(weekActivities: week)),
  ),
);

void main() {
  testWidgets('shows the week split and says it is on 80/20', (t) async {
    // 5 zones: easy = Z1+Z2, threshold = Z3+Z4, hard = Z5.
    await pump(t, [
      act('a', [2400, 1200, 300, 0, 0]), // 3600 easy, 300 threshold
      act('b', [0, 0, 0, 0, 300]), // 300 hard
    ]);
    expect(find.byKey(const ValueKey('weekly-intensity')), findsOneWidget);
    expect(find.text('86% easy · 7% threshold · 7% hard'), findsOneWidget);
    expect(find.text('On 80/20'), findsOneWidget);
    // Without a longer window only this week's bar shows.
    expect(find.text('This week'), findsOneWidget);
  });

  testWidgets('the last four weeks lead, this week follows', (t) async {
    final week = [
      act('w', [900, 0, 900, 0, 0]), // 50 % easy this week
    ];
    final recent = [
      ...week,
      act('o1', [7200, 0, 0, 0, 0]),
      act('o2', [5400, 0, 600, 0, 0]),
    ];
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: WeeklyIntensityBar(
            weekActivities: week,
            recentActivities: recent,
          ),
        ),
      ),
    );
    expect(find.text('Last 4 weeks'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('90% easy · 10% threshold · 0% hard'), findsOneWidget);
    expect(find.text('50% easy · 50% threshold · 0% hard'), findsOneWidget);
    // Judged on the four weeks, not the rough week.
    expect(find.text('Too much above easy'), findsNothing);
  });

  testWidgets('too much above easy is flagged', (t) async {
    await pump(t, [
      act('a', [900, 0, 1500, 0, 0]),
    ]);
    expect(find.text('Too much above easy'), findsOneWidget);
  });

  testWidgets('without zone data it says what is missing', (t) async {
    await pump(t, [
      LocalActivity(
        id: 'm',
        date: '2026-12-07',
        type: 'Run',
        name: 'Manual',
        distance: null,
        movingTime: 3600,
        trainingLoad: null,
        raw: const {'id': 'm'},
        syncedAt: DateTime(2026, 12, 7),
      ),
      act('short', [300, 0, 0, 0, 0]),
    ]);
    expect(find.byKey(const ValueKey('weekly-intensity')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('weekly-intensity-empty')),
      findsOneWidget,
    );
  });
}
