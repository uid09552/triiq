# Harden TriIQ before adding new features

TriIQ's biggest problems are not missing features. Code it already has goes untested on merge, is fragile on large accounts, and has never been tried on a device. **No workflow runs `flutter test`**, so the 1,653-test suite guards nothing on merge ([android-release.yml](https://github.com/uid09552/triiq/blob/main/.github/workflows/android-release.yml)). **Every Intervals.icu sync goes through Dio's generated 3 s receive timeout**, and "sync everything" asks for all history since 2000 in one request ([api.dart](https://github.com/uid09552/triiq/blob/main/lib/client/intervalls/src/api.dart), [sync_service.dart](https://github.com/uid09552/triiq/blob/main/lib/data/sync/sync_service.dart)). The release pipeline still builds only an APK, and the Play items #124 left open (16 KB pages, `enableEdgeToEdge()`, the console forms) are still open ([PR #124](https://github.com/uid09552/triiq/pull/124)). Competitors set a different bar. The most valued feature is a structured workout that shows up on the watch, and TriIQ can deliver that through Intervals.icu without any server ([Zwift Insider](https://zwiftinsider.com/intervals-integration/)). Field failures are also invisible today, because nothing in `lib/` installs a global error handler. The five improvements that matter most are, in order: a CI test gate, resilient chunked sync, a real Play release path with device QA, verified workout push to devices, and local-first diagnostics. All five fit a no-server app. None of them repeats the UX, safety, Design.md and predictive-back work merged in #105, #123 and #124. The 1.0.0 version bump sits in open PR #125, while `main` still reads `0.9.6+1` ([pubspec.yaml](https://github.com/uid09552/triiq/blob/main/pubspec.yaml)), so this report treats the bump as already in flight.

## Features ship tested but never reach a phone

The repo has a consistent pattern. PRs #105, #107, #109, #123, #124 and #125 each come with unit and widget tests, and each says **"Not tried on a device"** ([PR list](https://github.com/uid09552/triiq/pulls?q=is%3Apr)). The okf status matrix says the same about several features. The Android home-screen widget is "implemented, not yet device-tested". Notifications are marked "Windows build untested". The best-efforts pace response is "not yet checked against the live API" ([docs/okf.md](https://github.com/uid09552/triiq/blob/main/docs/okf.md)). Five openspec changes still have unchecked tasks, and most of those tasks are manual Android or Windows checks, such as `adb dumpsys jobscheduler` for background sync and the arrow keys on Windows for the calendar generator ([openspec/changes](https://github.com/uid09552/triiq/tree/main/openspec/changes)).

That gap is made worse by a CI setup that verifies almost nothing. The only workflow that builds code runs `flutter analyze --no-fatal-infos --no-fatal-warnings`, then `flutter build apk --release` with up to four retries. It runs on pushes to `main`, and there is no PR-check workflow at all ([android-release.yml](https://github.com/uid09552/triiq/blob/main/.github/workflows/android-release.yml)). The suite has known flakes: `hold_peeks_test` hung under full-suite load, and the Today skeleton was pulled twice because its pulse timer outlived teardown ([PR #123](https://github.com/uid09552/triiq/pull/123), [PR #105](https://github.com/uid09552/triiq/pull/105)). With no CI run, those flakes surface only when someone happens to run the suite locally. A date-dependent test that failed on `main` in #107 shows that regressions do land unnoticed ([PR #107](https://github.com/uid09552/triiq/pull/107)). Quality debt grows in the same blind spot. About 62 `catch (_)` blocks swallow errors outside the generated client. Seven screen and tool files run past 975 lines, and `training_data_tools.dart` is the largest at 1,999. The v2→v8 migration chain is tested only with hand-built fixtures, never by walking a real old database forward ([app_database.dart](https://github.com/uid09552/triiq/blob/main/lib/data/db/app_database.dart)).

## A 3-second timeout governs years of training history

`SyncService._fetchRange` fetches wellness, activities and events one after another, each as a single call. There is no paging, no try/catch, no retry and no handling of HTTP 429, and `SyncScope.all` requests `DateTime(2000,1,1)` to today in one go ([sync_service.dart](https://github.com/uid09552/triiq/blob/main/lib/data/sync/sync_service.dart)). The client is built with the generator's defaults of `connectTimeout 5000 ms` and `receiveTimeout 3000 ms`. Only best efforts and performance curves raise them, to 60 s and 30 s ([api.dart](https://github.com/uid09552/triiq/blob/main/lib/client/intervalls/src/api.dart), [best_efforts.dart](https://github.com/uid09552/triiq/blob/main/lib/evaluation/best_efforts.dart)). Intervals.icu also limits clients to **10 calls per second per IP**, on top of per-key limits ([API cookbook](https://forum.intervals.icu/t/intervals-icu-api-integration-cookbook/80090)). The code also does several things well: concurrent syncs are de-duplicated, offline writes flush first, and sync state is recorded only at the end, so a failed run self-heals on the next try. Nobody has measured how often large accounts actually hit the timeout. The risk is still the most plausible cause of a first sync failing for an athlete with years of data, and that is exactly the athlete Intervals.icu attracts. Background sync adds to the problem. WorkManager runs "can be delayed or skipped by OEM battery savers" because there is no foreground service and no battery-exemption prompt, and Windows has no background sync at all ([docs/okf.md §4](https://github.com/uid09552/triiq/blob/main/docs/okf.md)).

## The Play launch is blocked by packaging, not product

Most of the product work for a launch is done. EN and DE ship with 1,945 keys each and full parity. Onboarding, a privacy page and a Data safety draft all exist. Target API 36 and predictive back are done ([docs/play-store.md](https://github.com/uid09552/triiq/blob/main/docs/play-store.md)). The work that remains is mechanical. Play requires an **Android App Bundle**, but CI never runs `flutter build appbundle`. Without the keystore secrets, CI silently signs the APK with a debug key, so "updates over an installed copy will fail whenever that key changes" ([android-release.yml](https://github.com/uid09552/triiq/blob/main/.github/workflows/android-release.yml)). The 16 KB page-size check runs only as a warning, and `sqlite3_flutter_libs` is the likely offender. The deadline is **1 Feb 2027**. Edge-to-edge still has to be verified at 360 dp on Android 16, and the Data safety and Health apps answers are drafted but not submitted ([docs/play-store.md](https://github.com/uid09552/triiq/blob/main/docs/play-store.md), [PR #124](https://github.com/uid09552/triiq/pull/124)). Issues #110 and #122 were closed by #123 with this work still outstanding, so follow-up issues should reference them. Windows is called a supported target, yet it has no CI build and no installer. The 1.0 therefore needs either an MSIX job or an explicit "Android first" scope.

## Competitors win on the watch, and Intervals.icu is the free bridge

The 2026 market leaders compete on adaptive replanning, readiness-driven changes, race-day plans, and structured sessions that reach the device. TriCoach sends bricks as multisport and swims as pool workouts to the watch ([TriCoach](https://apps.apple.com/us/app/tricoach-triathlon-training/id6816558399)). TriDot's RaceX exports a bike power plan ([TriDot](https://tridot.com/resources/post/dialing-in-your-triathlon-race-pacing-with-racex-tridot-triathlon-talk)). Direct device APIs are not an option for TriIQ. Garmin stopped accepting new Connect Developer applicants in 2026 ([the5krunner](https://the5krunner.com/2026/09/14/garmin-developer-api-access-paused/)), and its new Personal API is read-only and "not intended for commercial applications serving multiple end users" ([Garmin FAQ](https://developer.garmin.com/gc-developer-program/personal/personal-faq/)). Strava's 2026 terms tell developers who use API data "in AI models or similar applications" to stop and seek written guidance ([Terra](https://tryterra.co/blog/strava-api-changes-2026)). Newer apps such as Blocks reach Garmin through Intervals.icu workout sync instead ([the5krunner](https://the5krunner.com/2026/09/23/blocks-ai-native-training-platform/)), because Intervals pushes planned workouts to Garmin, Wahoo and Zwift.

TriIQ already writes events with an `external_id`, and it puts session text in `description` (`lib/plan/plan_writer.dart`). It is not yet known whether those events arrive on devices as structured workouts. okf records that the model writes the step syntax and that `push_errors` from the created event are never read ([docs/okf.md §4](https://github.com/uid09552/triiq/blob/main/docs/okf.md)). There is also an open forum report that API events carrying only `workout_doc` download as empty FIT files ([forum](https://forum.intervals.icu/t/events-created-via-api-with-workout-doc-the-web-download-produces-an-empty-fit-while-the-api-download-does-not-which-representation-feeds-device-sync/132326)). Checking this pipeline turns an existing capability into the feature competitors charge $17–29 a month for. That pricing is TriIQ's opening: its BYO-key model sits next to Intervals.icu's $4 Supporter tier ([intervals.icu pricing](https://www.intervals.icu/pricing)).

Raw chat is no longer a moat. Intervals.icu now has an official MCP connector in beta that lets Claude read a user's account directly ([forum](https://forum.intervals.icu/t/intervals-icu-connector-official-mcp-beta-testers-needed/133365)). The research on LLM plans points to the same remedy. Expert coaches found that ChatGPT plans fall short on "progression control, individualized monitoring, injury risk management" ([PMC10915606](https://pmc.ncbi.nlm.nih.gov/articles/PMC10915606)). That argues for validating model output in code, which TriIQ started in #123. It also argues for running the eval suite that exists but whose "Tested models" table is still empty ([PR #123](https://github.com/uid09552/triiq/pull/123)).

## Field failures stay invisible without diagnostics

Nothing in `lib/` sets `FlutterError.onError`, `PlatformDispatcher.onError` or `runZonedGuarded`. The code has about 145 `print`/`debugPrint` calls, and the Play draft declares no diagnostics collection ([docs/play-store.md](https://github.com/uid09552/triiq/blob/main/docs/play-store.md)). Almost nothing has been device-tested, and the riskiest components are OEM-dependent (WorkManager, the widget, notifications). That means nobody will hear about the failures users hit. The option that fits a no-server, privacy-first design is a local rotating error log with a "share diagnostics" export, which needs no consent flow and no backend. `sentry_flutter` could be an opt-in second step. It supports Windows native crashes in v10 and can point at a self-hosted or GlitchTip DSN ([Sentry v10 migration](https://docs.sentry.io/platforms/dart/guides/flutter/migration/v9-to-v10/)). If it is added, the Data safety form has to change. It ranks below workout push only because it improves the app indirectly.

Several candidates did not make the top five. Health Connect is blocked on Dart 3.12, Flutter 3.44, compileSdk 37 and a `FlutterFragmentActivity` switch, and it only helps users whose watch does not already feed Intervals ([pub.dev health](https://pub.dev/packages/health)). A race-day pacing and fuelling planner is a strong differentiator, but it is new scope and comes better once the basics are sound. Windows background sync and an MSIX installer matter if Windows stays in the 1.0 scope. Running the AI eval suite on the default models is cheap, but it needs keys and cost, and finishing #114 is its own task. Bulk event upsert (`events/bulk?upsert=true`) and gear mileage from the already-generated client are good small follow-ups ([forum](https://forum.intervals.icu/t/uploading-planned-workouts-to-intervals-icu/63624)).

## Conclusion

TriIQ has a broad feature set, a sensible privacy stance and a price advantage. What holds it back is proof, not product: proof that the tests run, that sync holds up on a five-year account, that the build Play receives is signed and compliant, and that a planned session actually reaches a Garmin. The ranking follows from that. The first three items lower the chance of a bad 1.0, the fourth makes TriIQ competitive at the point athletes care about most, and the fifth makes the next round of bugs visible. A useful rule for future PRs is that "Not tried on a device" should block a merge, not just go in the PR description.

## Top 5 improvements

### 1. [P1] Run `flutter test` in CI on every pull request

## Problem
- `.github/workflows/android-release.yml` runs `flutter analyze --no-fatal-infos --no-fatal-warnings`, then `flutter build apk`. No workflow runs `flutter test`, and none triggers on pull requests (only `docs.yml`, `sbom.yml` and `cleanup-prereleases.yml` exist besides it).
- About 1,653 tests (PR #123) protect nothing on merge. A date-dependent test already failed on `main` (PR #107), which led to the injectable clock in #121.
- Known flakes have no regular signal: the `hold_peeks_test` "activities list row" hang (PR #123), the sparkle splash hang (PR #109), and the Today skeleton timer that stays pending at teardown (PR #105, #123).

## Proposal
- Add `.github/workflows/ci.yml`, triggered on `pull_request` and `push` to `main`. It runs `flutter pub get`, `flutter analyze` (fatal on errors and warnings, infos allowed for the generated client), and `flutter test --timeout 120s`, sharded with `--total-shards/--shard-index` if the run is slow.
- Pin the same Flutter version as the release workflow (3.41.7).
- Make the release workflow depend on the test job, or require the check through branch protection.
- Tag the known flaky tests and track them in a follow-up rather than skipping them silently.
- Add one migration test that opens a real v1/v2 schema DB and upgrades it step by step to v8 (`lib/data/db/app_database.dart`).

## Acceptance criteria
- [ ] A PR that breaks any test shows a failing required check.
- [ ] CI runs `flutter analyze` with warnings fatal and passes on `main`.
- [ ] Full suite finishes in CI under 20 min wall-clock.
- [ ] The release workflow cannot publish when tests fail.
- [ ] A v1→v8 migration test exists and passes.
- [ ] CLAUDE.md "Commands" mentions the CI gate.

### 2. [P1] Make Intervals.icu sync chunked, time-bounded and retrying

## Problem
- `lib/data/sync/sync_service.dart` `_fetchRange` makes three sequential whole-range calls (wellness, activities, events) with no paging, try/catch, retry or 429/backoff handling.
- `SyncScope.all` requests `DateTime(2000,1,1)` to today in one call. Onboarding offers this scope (`lib/onboarding/onboarding_screen.dart`).
- `IntervallsClient()` uses the generated defaults `connectTimeout 5000 ms` and `receiveTimeout 3000 ms` (`lib/client/intervalls/src/api.dart` L37–38, `lib/data/intervals_session.dart` L61). Only best efforts and curves raise them (60 s / 30 s).
- Intervals.icu enforces 10 calls/s per IP plus per-key limits ([API cookbook](https://forum.intervals.icu/t/intervals-icu-api-integration-cookbook/80090)).
- Writes are not in one transaction, and wellness can land before activities fail. Sync state is only recorded at the end (self-healing but not resumable).

## Proposal
- Configure Dio in `intervals_session.dart` with timeouts suited to sync (e.g. connect 10 s, receive 30 s), not the generator defaults. Do not edit the generated client.
- Split history fetches into chunks, for example 90-day windows from newest to oldest, and record a per-type high-water mark after each chunk so an interrupted sync resumes.
- Retry with exponential backoff and jitter on timeouts, 5xx and 429 (honour `Retry-After`), with a small fixed number of attempts.
- Show chunk progress ("Synced 2023 of 2018–2026") in onboarding and on manual "Sync everything".
- Map `DioException` to typed, localized errors (EN/DE) instead of a generic "sync failed".

## Acceptance criteria
- [ ] A full-history sync on a multi-year account completes without a timeout (live test in `test/sync_live_test.dart`, key-gated).
- [ ] Killing the app mid-sync and reopening resumes from the last completed chunk.
- [ ] Unit tests cover the 429 + `Retry-After`, timeout and 5xx retry paths with a fake Dio adapter.
- [ ] Requests never exceed 10/s (asserted in tests).
- [ ] Users see progress and a specific, localized error message.
- [ ] okf.md sync section updated.

### 3. [P1] Ship a signed AAB and close the #110/#124 device checks

## Problem
- The release workflow only runs `flutter build apk --release`. There is no `appbundle`, and Play requires an AAB for new apps (`.github/workflows/android-release.yml` L142).
- Without keystore secrets the APK is signed with a debug key, and "updates over an installed copy will fail whenever that key changes" (same file).
- Still open from #110, per PR #123 and #124: the 16 KB page-size check runs only as a warning (`sqlite3_flutter_libs` the likely offender, deadline 1 Feb 2027), `enableEdgeToEdge()` is not in `MainActivity`, insets are unverified at 360 dp on Android 16, and the Data safety and Health apps forms are drafted but not submitted (`docs/play-store.md`).
- PRs #105, #107, #109, #123, #124 and #125 all say "Not tried on a device". Greyscale and 200 % text are unchecked (PR #105). The widget is "not yet device-tested" (`docs/okf.md` status matrix).
- The 1.0.0 version bump is in open PR #125, and `main` is `0.9.6+1`. This issue covers packaging and QA, not the bump.

## Proposal
- Add `flutter build appbundle --release` to the release workflow, and upload the `.aab` as an artifact next to the APK.
- Fail tag and release builds when keystore secrets are missing. Keep debug signing only for non-release runs.
- Make `tool/check_android_release.sh` fail (not warn) on 16 KB alignment for release tags. Upgrade or replace the offending native lib.
- Add `enableEdgeToEdge()` to `MainActivity` and verify insets.
- Write `docs/device-qa.md`, a short checklist run before each release: Android 16 at 360 dp, 200 % text, TalkBack, greyscale, one OEM device (Samsung or Xiaomi) for WorkManager, widget and notifications, and Windows 11. Close the manual openspec tasks it covers.
- Submit the Play forms from the `docs/play-store.md` drafts.

## Acceptance criteria
- [ ] The release workflow produces a release-signed `.aab`, and a tag build without secrets fails.
- [ ] The 16 KB check passes as a hard gate.
- [ ] `enableEdgeToEdge()` is present, and screenshots at 360 dp on Android 16 show no clipped insets.
- [ ] The device QA checklist is completed once, with the results linked in the PR.
- [ ] The Data safety and Health apps forms are submitted (status noted in `docs/play-store.md`).
- [ ] Open openspec manual tasks for background-sync and training-calendar-generator are checked or re-filed.

### 4. [P2] Verify that planned sessions reach Garmin, Wahoo and Zwift via Intervals.icu

## Problem
- Athletes value structured workouts that arrive on the watch or bike computer, including bricks and pool swims ([TriCoach](https://apps.apple.com/us/app/tricoach-triathlon-training/id6816558399), [Transition](https://play.google.com/store/apps/details?id=com.transition.app&hl=en_US)).
- Direct device APIs are closed or unsuitable: the Garmin Connect Developer Program is paused ([the5krunner](https://the5krunner.com/2026/09/14/garmin-developer-api-access-paused/)), and the Garmin Personal API is read-only and not for multi-user apps ([FAQ](https://developer.garmin.com/gc-developer-program/personal/personal-faq/)).
- Intervals.icu pushes planned workouts to Garmin, Wahoo and Zwift ([Zwift Insider](https://zwiftinsider.com/intervals-integration/)), and other AI apps already use this route ([Blocks](https://the5krunner.com/2026/09/23/blocks-ai-native-training-platform/)).
- TriIQ writes events with `description` and `external_id` (`lib/plan/plan_writer.dart`, `lib/data/pending_writes.dart`). However, the model writes the step syntax and `push_errors` on the created event are never read (`docs/okf.md` §4 "Workout steps").
- API events that carry only `workout_doc` reportedly download as empty FIT files ([forum](https://forum.intervals.icu/t/events-created-via-api-with-workout-doc-the-web-download-produces-an-empty-fit-while-the-api-download-does-not-which-representation-feeds-device-sync/132326)).

## Proposal
- Validate model-written step text against the Intervals workout grammar in code before writing. Reject or repair invalid steps and fall back to a plain description.
- Read `push_errors` from the `createEvent`/`updateEvent` response, store them on the plan session, and show a per-session "Not sent to device" badge with the reason.
- Add a key-gated live test that creates a structured run, bike and swim event and asserts that the FIT/ZWO download is non-empty.
- Add a one-time hint in Plan/Calendar that links the user to the "upload planned workouts" setting for Garmin/Wahoo in Intervals.icu.
- Optional: switch whole-plan writes to `POST /events/bulk?upsert=true` keyed on `external_id` to stay under rate limits and make replays idempotent ([forum](https://forum.intervals.icu/t/uploading-planned-workouts-to-intervals-icu/63624)).

## Acceptance criteria
- [ ] Invalid step syntax is caught by a unit-tested validator before any API write.
- [ ] `push_errors` are persisted and shown in the session detail (EN/DE).
- [ ] The live test confirms non-empty workout exports for run, bike and swim.
- [ ] A plan written from TriIQ appears as a structured workout on a Garmin or Wahoo device in a manual check (noted in device QA).
- [ ] okf.md "Workout steps" gap entry updated.

### 5. [P2] Add local-first error capture and a "share diagnostics" export

## Problem
- Nothing in `lib/` sets `FlutterError.onError`, `PlatformDispatcher.onError` or `runZonedGuarded`. There are about 145 `print`/`debugPrint` calls and about 62 swallowed `catch (_)` blocks outside the generated client.
- `pubspec.yaml` has no crash reporter, and `docs/play-store.md` declares "App activity, diagnostics: No".
- The riskiest components are OEM-dependent and untested on devices: WorkManager "can be delayed or skipped by OEM battery savers", the widget is "not yet device-tested", and Windows notifications are untested (`docs/okf.md`). Field failures are therefore invisible.

## Proposal
- Install global handlers in `main.dart` that write to a rotating local log file (size-capped, on-device only). The log strips API keys, OAuth tokens, LLM prompts and health values.
- Add Settings → "Share diagnostics", which exports the log plus app version, platform, schema version and last sync state through the share sheet (Android) or "Save as" (Windows).
- Replace the swallowed `catch (_)` blocks in sync, background tasks, notifications and the widget with logged catches.
- Optionally, as a follow-up, add an opt-in `sentry_flutter` reporter (off by default, `sendDefaultPii: false`, no replay or tracing, self-hostable DSN), with the Data safety form updated before release ([Sentry v10](https://docs.sentry.io/platforms/dart/guides/flutter/migration/v9-to-v10/)).

## Acceptance criteria
- [ ] Uncaught Dart and platform errors are written to the local log on Android and Windows.
- [ ] A test asserts that the redaction removes keys, tokens and prompt text.
- [ ] "Share diagnostics" works on Android and Windows and is localized EN/DE.
- [ ] No network transmission happens without explicit opt-in. Privacy and Play docs are updated if a remote reporter is added.
- [ ] Swallowed catches in the sync, background and notification paths log at least a one-line reason.
