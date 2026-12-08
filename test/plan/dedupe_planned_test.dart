import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/data/models/local_event.dart';
import 'package:triiq/plan/dedupe_planned.dart';

LocalEvent ev(
  String id, {
  String name = 'Tempo',
  int minutes = 40,
  String category = 'WORKOUT',
  Map<String, dynamic> raw = const {},
}) => LocalEvent(
  id: id,
  date: '2026-12-09',
  category: category,
  type: 'Run',
  name: name,
  description: null,
  plannedLoad: 76,
  plannedTime: minutes * 60,
  plannedDistance: null,
  indoor: false,
  raw: raw,
  syncedAt: DateTime(2026, 12, 8),
);

void main() {
  test('an exact repeat is dropped, a different session is kept', () {
    final out = dedupePlanned([
      ev('1'),
      ev('2'),
      ev('3', minutes: 60),
      ev('4', name: 'Other'),
    ]);
    expect([for (final e in out) e.id], ['1', '3', '4']);
  });

  test('notes pass through even when identical', () {
    final out = dedupePlanned([
      ev('1', category: 'NOTE'),
      ev('2', category: 'NOTE'),
    ]);
    expect(out, hasLength(2));
  });
}
