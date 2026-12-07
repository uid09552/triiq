import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/models/local_activity.dart';
import 'package:triiq/evaluation/session_highlights.dart';
import 'package:triiq/l10n/app_localizations.dart';
import 'package:triiq/screens/activities/highlights_card.dart';

LocalActivity ride(
  String id,
  String date, {
  int secs = 3600,
  int? load = 50,
  double? watts = 200,
  double? hr = 140,
  String type = 'Ride',
}) => LocalActivity(
  id: id,
  date: date,
  type: type,
  name: 'Session',
  distance: null,
  movingTime: secs,
  trainingLoad: load,
  raw: {
    'id': id,
    if (watts != null) 'icu_weighted_avg_watts': watts,
    if (hr != null) 'average_heartrate': hr,
  },
  syncedAt: DateTime(2026, 12, 1),
);

void main() {
  test('efficiency compares with the median of similar earlier sessions', () {
    final me = ride('me', '2026-11-20', watts: 210, hr: 140); // 1.5
    final history = [
      for (var i = 1; i <= 4; i++)
        ride('h$i', '2026-11-${10 + i}', watts: 200, hr: 140), // 1.4286
    ];
    final h = computeHighlights(me, history);
    expect(h.efficiency, closeTo(1.5, 1e-9));
    expect(h.efficiencySamples, 4);
    expect(h.efficiencyDeltaPercent, closeTo(5.0, 0.1));
    expect(h.efficiencyIsPower, isTrue);
  });

  test('too few similar sessions: no comparison, factor still shown', () {
    final h = computeHighlights(ride('me', '2026-11-20'), [
      ride('a', '2026-11-18'),
      ride('b', '2026-11-17', secs: 600), // not a similar duration
    ]);
    expect(h.efficiency, isNotNull);
    expect(h.efficiencyDeltaPercent, isNull);
  });

  test('rest days count the gap since the previous session, any sport', () {
    final h = computeHighlights(ride('me', '2026-11-20'), [
      ride('r', '2026-11-17', type: 'Run'),
      ride('later', '2026-11-25'),
    ]);
    expect(h.restDays, 2);
  });

  test('week share uses the Monday-Sunday week', () {
    // 2026-11-18 is a Wednesday: week 16.-22.
    final h = computeHighlights(ride('me', '2026-11-18', load: 40), [
      ride('a', '2026-11-16', load: 60),
      ride('b', '2026-11-22', load: 100),
      ride('outside', '2026-11-23', load: 500),
    ]);
    expect(h.weekLoad, 200);
    expect(h.weekSharePercent, 20);
  });

  test('ranks need a pool of at least five sessions', () {
    final few = computeHighlights(ride('me', '2026-11-20'), [
      ride('a', '2026-11-10'),
    ]);
    expect(few.longestRank, isNull);

    final pool = [
      for (var i = 1; i <= 5; i++)
        ride('p$i', '2026-11-0$i', secs: 1800, load: 30),
    ];
    final h = computeHighlights(ride('me', '2026-11-20', secs: 7200), pool);
    expect(h.longestRank, 1);
    expect(h.loadRank, 1);
    expect(h.rankPool, 6);
  });

  test('no heart rate: no efficiency; empty when nothing is known', () {
    final h = computeHighlights(
      ride('me', '2026-11-20', hr: null, load: null),
      const [],
    );
    expect(h.efficiency, isNull);
    expect(h.isEmpty, isTrue);
  });

  testWidgets('the card says how this session compares', (tester) async {
    final history = [
      for (var i = 1; i <= 4; i++)
        ride('h$i', '2026-11-${10 + i}', watts: 200, hr: 140),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: SessionHighlightsCard(
            activity: ride('me', '2026-11-20', watts: 210, hr: 140),
            history: (_, _) async => history,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Compared with your usual'), findsOneWidget);
    expect(
      find.textContaining('more efficient than your last 4'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('hl-rest')), findsOneWidget);
  });
}
