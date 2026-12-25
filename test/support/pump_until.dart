import 'package:flutter_test/flutter_test.dart';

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
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 60));
  }
}

/// [pumpUntil] something matches [finder].
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) =>
    pumpUntil(tester, () => finder.evaluate().isNotEmpty);
