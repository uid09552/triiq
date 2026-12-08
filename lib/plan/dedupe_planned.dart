import '../data/models/local_event.dart';

/// Drops a planned training session that another entry on the same day
/// repeats exactly — same sport, name, duration and load — as happens when
/// a TriIQ plan session and its copy in Intervals.icu both reach the cache.
/// The TriIQ plan session wins over the plain copy; order is kept, and
/// anything that isn't training (notes, holidays, races' containers) passes
/// through untouched.
List<LocalEvent> dedupePlanned(List<LocalEvent> events) {
  String key(LocalEvent e) => [
    e.date,
    (e.type ?? '').toLowerCase(),
    (e.name ?? '').trim().toLowerCase(),
    e.plannedTime ?? '',
    e.plannedLoad ?? '',
  ].join('|');

  final kept = <LocalEvent>[];
  final at = <String, int>{};
  for (final e in events) {
    if (!e.isTraining) {
      kept.add(e);
      continue;
    }
    final k = key(e);
    final i = at[k];
    if (i == null) {
      at[k] = kept.length;
      kept.add(e);
    } else if (e.isPlanSession && !kept[i].isPlanSession) {
      kept[i] = e;
    }
  }
  return kept;
}
