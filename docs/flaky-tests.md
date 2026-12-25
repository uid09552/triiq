# Known flaky tests

CI (`.github/workflows/ci.yml`) runs the whole suite on every pull request.
Flaky tests are **not skipped**; they are listed here so a red run can be
recognised and the underlying cause fixed. CI does not retry: re-run the failed
shard by hand, and if a test outside this list fails, treat it as a real
regression. In new tests wait for a condition with `pumpUntil`; where there is none, use
`ioDelay` inside `tester.runAsync`, not a plain `Future.delayed`.

| Test | Symptom | Reference |
| --- | --- | --- |
| `hold_peeks_test` — "activities list row" | hangs | PR #123 |
| sparkle splash | hangs waiting for the animation | PR #109 |
| `review_fixes_test` "#44 Statistics fits a narrow phone in German", `activity_detail_screen_test` "This year card is left out…" | pending 10 s sqflite timer at teardown, only under CI load | PR #132 |
| whole shard | `flutter test` finishes its tests but the process hangs until the job limit (seen on shards 3 and 4) | PR #132 |
| `calendar_settings_section_test` "send plan" | created fewer workouts than expected: fixed real-time wait too short under CI load (now 1.5 s) | this fix |
| `train_now_today_test` "Undo puts the replaced plan session back" | snackbar missing: fixed real-time wait too short under CI load (now 1.6 s) | this fix |
| `llm_models_section_test` "chat shows the switch note" | pending 10 s sqflite timer from the chat starter-facts query; test now waits for it | this fix |
| `activity_detail_insights_test`, `activity_detail_analysis_test`, `extras_screens_test` | finder runs before async loading finished: fixed real-time waits too short under CI load (now 1.2–2 s) | this fix |
| any widget test that leaves a database read running | "A Timer is still pending even after the widget tree was disposed" (sqflite's 10 s lock-warning timer) | `useTempAppDatabase` switches that warning off (`lockWarningDuration = null`) |
| any test whose widgets read the shared database | "failed after test completion": `database has already been closed` or `disk I/O error`, a background read outliving the test | `useTempAppDatabase` now calls `AppDatabase.quiesce()` before closing: it waits for the open, runs a barrier read and waits until nothing asked for the handle for 60 ms |
| whole shard "hang", run 48955840669 (#153) | not a hang: the 7 min per-attempt cap killed attempts that were still finishing tests | cap raised to 18 min, retries removed |
| `compare_screen_test`, `activity_detail_screen_test` "manual action…", `knowledge_library_screen_test` switch, `extras_screens_test` best efforts, `today_screen_replan_test`, `review_fixes_test` #41 | finder or count checked before async work finished: fixed number of real-time waits | wait for the condition with `pumpUntil` (`test/support/pump_until.dart`) |
| `plan_screen_test` | failed after completion: database closed under a background read | tearDown calls `quiesce()` before closing |
| any widget test with a fixed real-time wait (last seen: `knowledge_library_screen_test` "importing a file…", PR #166) | widgets missing because SQLite had not answered yet on a loaded runner | waits use `ioDelay` (`test/support/pump_until.dart`), which also waits for SQLite round trips |
| Today skeleton | a timer stays pending at teardown | PR #105, #123 |

Date-dependent tests must use the injectable clock (`debugSetClock`, see
`lib/util/clock.dart`) instead of `DateTime.now()`.

## Diagnosing a hung shard

Each shard writes a JSON report (`report.json`). When the run fails or hits the
step timeout, `tool/ci_hang_report.py` prints the tests that started but never
finished, and the report is uploaded as the `test-report-shard-<n>` artifact.
Add the culprit to the table above with a link to the fix.
