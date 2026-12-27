import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/plan/knowledge.dart';
import 'package:triiq/plan/swim_technique.dart';
import 'package:triiq/screens/today/technique_sets_screen.dart';
import 'package:triiq/widgets/swim_technique_card.dart';

void main() {
  final knowledge = KnowledgeRepository(
    loadAsset: () async => File('docs/okf.md').readAsStringSync(),
  );

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    Brightness brightness = Brightness.light,
  }) async {
    tester.view.physicalSize = const Size(360, 3000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('de'),
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final brightness in Brightness.values) {
    testWidgets('German drill text at 2x (${brightness.name})', (tester) async {
      await pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: SwimTechniqueCard(setId: 'spec_catch', knowledge: knowledge),
          ),
        ),
        brightness: brightness,
      );
      expect(find.text('Wasserfassen unter Last'), findsOneWidget);
      expect(find.byKey(const ValueKey('technique-shoulder')), findsOneWidget);
      await tester.tap(find.text('Wriggen vorn'));
      await tester.pumpAndSettle();
      expect(
        find.text('Wasser nach hinten drücken, nicht nach unten.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the set list fits at 2x (${brightness.name})', (tester) async {
      await pump(
        tester,
        TechniqueSetsScreen(
          minutes: 45,
          level: SwimLevel.specialist,
          knowledge: knowledge,
        ),
        brightness: brightness,
      );
      expect(
        find.byKey(const ValueKey('technique-set-spec_race')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('an unknown set draws nothing', (tester) async {
    await pump(
      tester,
      Scaffold(
        body: SwimTechniqueCard(setId: 'nope', knowledge: knowledge),
      ),
    );
    expect(find.byKey(const ValueKey('swim-technique-card')), findsNothing);
  });
}
