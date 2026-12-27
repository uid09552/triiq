import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/planned_items.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/plan/knowledge.dart';
import 'package:triiq/plan/plan_models.dart';
import 'package:triiq/screens/calendar/calendar_data.dart';
import 'package:triiq/screens/calendar/day_section.dart';

void main() {
  PlanSession session({required bool sent}) => PlanSession(
    id: 7,
    weekIndex: 0,
    date: DateTime(2026, 11, 7),
    slot: SessionSlot.long,
    templateId: 'long_distance.long',
    name: 'Long endurance',
    sport: 'Ride',
    minutes: 150,
    load: 145,
    lowMinutes: 120,
    description: '- 15m 55%\n- 125m 70%\n- 10m 50%',
    intervalsEventId: sent ? '501' : null,
    status: sent ? PlanSessionStatus.created : PlanSessionStatus.planned,
  );

  Future<void> pump(WidgetTester tester, PlanSession s) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: SingleChildScrollView(
          child: DaySection(
            date: s.date,
            today: DateTime(2026, 11, 1),
            onDayActions: (_) {},
            data: CalendarData(
              eventsByDate: {
                '2026-11-07': [PlannedItemsRepository.toLocalEvent(s)],
              },
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('a local plan session is marked and opens its steps', (
    tester,
  ) async {
    await pump(tester, session(sent: false));

    expect(find.text('TriIQ plan'), findsOneWidget);
    expect(find.text('2h 30m'), findsOneWidget);
    expect(find.text('145'), findsWidgets);
    expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    // A session that only lives in TriIQ can always be deleted.
    await tester.tap(find.byKey(const ValueKey('card-menu-plan:7')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('delete-plan:7')), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('plan-session-7')));
    await tester.pumpAndSettle();

    expect(find.text('Only in TriIQ'), findsOneWidget);
    expect(find.textContaining('125m 70%'), findsOneWidget);
  });

  testWidgets('a sent plan session says so', (tester) async {
    await pump(tester, session(sent: true));

    expect(find.byIcon(Icons.cloud_done_outlined), findsOneWidget);
    // Deleting a sent one removes it in Intervals.icu too, so it needs a
    // connection, which the test doesn't have.
    expect(find.byType(PopupMenuButton<VoidCallback>), findsNothing);
    await tester.tap(find.byKey(const ValueKey('plan-session-7')));
    await tester.pumpAndSettle();
    expect(find.text('Sent to Intervals.icu'), findsOneWidget);
  });
}
