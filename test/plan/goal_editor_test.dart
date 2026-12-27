import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/plan/knowledge.dart';
import 'package:triiq/plan/plan_models.dart';
import 'package:triiq/screens/plan/goal_editor_screen.dart';

void main() {
  final knowledge = TrainingKnowledge.parse(
    File('docs/okf.md').readAsStringSync(),
  );

  Future<Goal? Function()> open(WidgetTester tester, Goal? initial) async {
    tester.view.physicalSize = const Size(900, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Goal? popped;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              popped = await Navigator.of(context).push<Goal>(
                MaterialPageRoute(
                  builder: (_) =>
                      GoalEditorScreen(knowledge: knowledge, initial: initial),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => popped;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  const tri = Goal(
    targetType: 'long_distance',
    sport: Goal.triathlon,
    weekdays: {2, 4, 6, 7},
    weeklyHours: 10,
  );

  testWidgets('the session mix starts at the template; 95% blocks save', (
    tester,
  ) async {
    final popped = await open(tester, tri);

    expect(find.text('Z2: 30%'), findsOneWidget);
    expect(find.text('Long: 40%'), findsOneWidget);
    expect(find.text('Total 100%'), findsWidgets);

    final z2 = tester.widget<Slider>(
      find.byKey(const ValueKey('goal-slot-z2')),
    );
    z2.onChanged!(25);
    await tester.pump();
    expect(find.byKey(const ValueKey('goal-slots-total')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('goal-slots-total'))).data,
      'Total 95%',
    );

    await save(tester);
    expect(find.textContaining('adds up to 95%'), findsOneWidget);
    expect(popped(), isNull);
  });

  testWidgets('the long ride and long run need different days', (tester) async {
    final popped = await open(tester, tri);

    await tester.tap(find.byKey(const ValueKey('long-day-Ride-6')));
    await tester.tap(find.byKey(const ValueKey('long-day-Run-6')));
    await tester.pump();
    await save(tester);
    expect(find.textContaining('different days'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('long-day-Run-7')));
    await tester.tap(find.byKey(const ValueKey('interval-day-2')));
    await tester.pump();
    await save(tester);

    final goal = popped()!;
    expect(goal.longDays, {'Ride': 6, 'Run': 7});
    expect(goal.intervalDays, {2});
    expect(goal.slotShares, isNull, reason: 'template mix left untouched');
  });

  testWidgets('unticking a training day clears preferences on it', (
    tester,
  ) async {
    final popped = await open(
      tester,
      tri.copyWith(longDays: {'Ride': 6, 'Run': 7}, intervalDays: {2}),
    );

    // The Saturday training-day chip (first "Sat" is the day picker).
    await tester.tap(find.widgetWithText(FilterChip, 'Sat').first);
    await tester.pump();
    expect(find.byKey(const ValueKey('long-day-Ride-6')), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Mon').first);
    await tester.pump();
    await save(tester);

    final goal = popped()!;
    expect(goal.weekdays, {1, 2, 4, 7});
    expect(goal.longDays, {'Run': 7});
    expect(goal.intervalDays, {2});
  });

  testWidgets('max sessions per day is stored', (tester) async {
    final popped = await open(tester, tri);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('per-day')),
        matching: find.text('1'),
      ),
    );
    await tester.pump();
    await save(tester);

    expect(popped()!.maxSessionsPerDay, 1);
  });

  SegmentedButton<int> strengthButton(WidgetTester tester) =>
      tester.widget<SegmentedButton<int>>(
        find.byKey(const ValueKey('strength-per-week')),
      );

  testWidgets('a new goal starts with one strength session a week', (
    tester,
  ) async {
    await open(tester, null);
    expect(strengthButton(tester).selected, {1});
  });

  testWidgets('a saved goal without strength keeps 0; 2 and a day save', (
    tester,
  ) async {
    final popped = await open(tester, tri);
    expect(strengthButton(tester).selected, {0});
    expect(find.byKey(const ValueKey('strength-day-2')), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('strength-per-week')),
        matching: find.text('2'),
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('strength-day-2')));
    await tester.tap(find.byKey(const ValueKey('strength-day-2')));
    await tester.pump();
    await save(tester);

    expect(popped()!.strengthPerWeek, 2);
    expect(popped()!.strengthDays, {2});
  });

  group('bricks', () {
    testWidgets('a new triathlon goal starts with bricks every 2nd week', (
      tester,
    ) async {
      final popped = await open(tester, null);
      await tester.tap(find.text('Triathlon'));
      await tester.pump();
      expect(find.byKey(const ValueKey('brick-dose')), findsOneWidget);
      await save(tester);
      expect(popped()!.brickEvery, 2);
      expect(popped()!.raceDistance, 'half70');
    });

    testWidgets('a saved triathlon goal keeps no bricks', (tester) async {
      final popped = await open(tester, tri);
      await save(tester);
      expect(popped()!.brickEvery, 0);
      expect(popped()!.raceDistance, isNull);
    });

    testWidgets('switching a run goal to triathlon takes the default', (
      tester,
    ) async {
      final popped = await open(
        tester,
        tri.copyWith(sport: 'Run', brickEvery: 0),
      );
      await tester.tap(find.text('Triathlon'));
      await tester.pump();
      await save(tester);
      expect(popped()!.brickEvery, 2);
      expect(popped()!.raceDistance, 'half70');
    });

    testWidgets('one session a day warns that bricks need two', (tester) async {
      await open(tester, tri.copyWith(brickEvery: 2));
      expect(find.byKey(const ValueKey('brick-needs-two')), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('per-day')),
          matching: find.text('1'),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('brick-needs-two')), findsOneWidget);
    });
  });

  testWidgets('a swim technique level is opt-in and saved', (tester) async {
    final popped = await open(tester, tri);
    expect(find.byKey(const ValueKey('swim-level')), findsOneWidget);
    await tester.tap(find.text('Specialist'));
    await tester.pump();
    expect(find.textContaining('healthy shoulders'), findsOneWidget);
    await save(tester);
    expect(popped()!.swimLevel, 'specialist');
  });
}
