import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/plan/knowledge.dart';
import 'package:triiq/plan/plan_models.dart';
import 'package:triiq/screens/plan/goal_editor_screen.dart';
import 'package:triiq/theme/app_theme.dart';

/// The goal editor on a 360 dp phone with the bundled fonts: any overflow
/// fails the test.
void main() {
  final knowledge = TrainingKnowledge.parse(
    File('docs/okf.md').readAsStringSync(),
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = FontLoader('DMSans');
    for (final weight in const ['400', '500', '700']) {
      loader.addFont(rootBundle.load('assets/fonts/DMSans-$weight.ttf'));
    }
    await loader.load();
  });

  for (final language in const ['en', 'de']) {
    for (final scale in const [1.0, 2.0]) {
      for (final eventDate in [null, DateTime(2027, 9, 29)]) {
        testWidgets('fits at 360 dp, $language, ${scale}x, $eventDate', (
          tester,
        ) async {
          tester.view.physicalSize = const Size(360, 6000);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);

          await tester.pumpWidget(
            MaterialApp(
              theme: buildAppTheme(Brightness.light),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              locale: Locale(language),
              home: GoalEditorScreen(
                knowledge: knowledge,
                initial: Goal(
                  targetType: 'long_distance',
                  sport: Goal.triathlon,
                  weekdays: const {1, 2, 4, 6},
                  weeklyHours: 8,
                  raceDistance: 'half70',
                  swimLevel: 'advanced',
                  brickEvery: 2,
                  eventDate: eventDate,
                ),
                defaults: knowledge.rules,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          // At large text the long choices become chips, words kept whole.
          if (scale == 2.0) {
            expect(
              tester.widget(find.byKey(const ValueKey('swim-level'))),
              isA<Wrap>(),
            );
          }
        });
      }
    }
  }
}
