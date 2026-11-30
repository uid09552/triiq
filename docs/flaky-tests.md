# Known flaky tests

CI (`.github/workflows/ci.yml`) runs the whole suite on every pull request.
Flaky tests are **not skipped**; they are listed here so a red run can be
recognised and the underlying cause fixed. Re-run the failed shard once; if a
test outside this list fails, treat it as a real regression.

| Test | Symptom | Reference |
| --- | --- | --- |
| `hold_peeks_test` — "activities list row" | hangs | PR #123 |
| sparkle splash | hangs waiting for the animation | PR #109 |
| `main_navigation_test` — "long-pressing the bar and More's top-right button open the arranger" | SQLite `disk I/O error (1802)` in a Linux sandbox, fails on `main` too; re-check on the CI runner | found while adding CI |
| Today skeleton | a timer stays pending at teardown | PR #105, #123 |

Date-dependent tests must use the injectable clock (`debugSetClock`, see
`lib/util/clock.dart`) instead of `DateTime.now()`.
