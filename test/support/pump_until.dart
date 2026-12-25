import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Lets real async work (database, fake network) run until [done] holds.
///
/// A fixed number of real-time waits is too short on a loaded CI runner and
/// makes a test flaky; this waits only as long as needed. It gives up
/// silently after [timeout], so the `expect` that follows reports what is
/// missing.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 20),
}) async {
  final watch = Stopwatch()..start();
  while (!done() && watch.elapsed < timeout) {
    await tester.runAsync(() => ioDelay(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// [pumpUntil] something matches [finder].
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) =>
    pumpUntil(tester, () => finder.evaluate().isNotEmpty);

Database? _barrier;

/// Opens the database [ioDelay] uses as its barrier. Called from `setUp`, in
/// the real async zone, which also starts sqflite's worker isolate.
Future<void> openIoBarrier() async {
  _barrier ??= await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );
}

/// Real time for background work, for use inside `tester.runAsync`: waits
/// [delay], then gives SQLite 15 round trips.
///
/// All databases share one worker isolate that answers in order, so each
/// query on a separate in-memory database lets a running chain of queries
/// (opening a database is a long one) advance by a step. That takes a few
/// milliseconds on a fast machine and stretches with a loaded one, where a
/// plain delay ends too early and the test then looks for widgets that are
/// not built yet (#153).
Future<void> ioDelay(Duration delay) async {
  await Future<void>.delayed(delay);
  for (var i = 0; i < 15; i++) {
    await _barrier?.rawQuery('SELECT 1');
  }
}
