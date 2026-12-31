import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/settings/weekly_targets_settings.dart';
import 'package:triiq/screens/today/today_home_cards.dart';

import 'support/pump_until.dart';

void main() {
  testWidgets('holding the week goal card shows the progress graphs', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(720, 1480);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final targets = WeeklyTargetsSettings.instance;
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: Scaffold(
          body: SingleChildScrollView(
            child: WeekGoalsCard(
              today: DateTime(2026, 11, 12),
              weekActivities: [
                LocalActivity(
                  id: 'a',
                  date: '2026-11-10',
                  type: 'Run',
                  name: 'Run',
                  movingTime: 3600,
                  distance: null,
                  trainingLoad: 50,
                  raw: const {},
                  syncedAt: DateTime(2026),
                ),
              ],
              weekEvents: const [],
              targets: targets,
            ),
          ),
        ),
      ),
    );

    await t.longPress(find.byKey(const ValueKey('week-goals-card')));
    await pumpUntilFound(t, find.byKey(const ValueKey('goal-history')));

    expect(find.byKey(const ValueKey('week-goal-sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('goal-pace-chart')), findsOneWidget);
    expect(find.text('Letzte 8 Wochen'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
