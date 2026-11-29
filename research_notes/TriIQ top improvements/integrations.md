# Platform & Integration Opportunities for TriIQ (as of Nov 2026)

Context checked in the repo: TriIQ already calls Intervals.icu `createEvent`/`updateEvent`/`deleteEvent` with an `external_id` (`lib/plan/plan_writer.dart`, `lib/data/pending_writes.dart`), `updateWellness`, `updateSettings`, `listActivities`, `getActivityStreams`, `listWellnessRecords`. The generated client also has gear (`ausrstung_api.dart`), library (`bibliothek_api.dart`), routes, weather, chats, custom items and shared-events APIs that app code does not call. No crash reporting, Health Connect, Strava or Garmin dependency in `pubspec.yaml`.

Research limits: this session could not open forum.intervals.icu, intervals.icu, communityhub.strava.com or techrepublic.com directly. Facts about those come from search-result summaries, so they are less certain than facts from fetched pages (pub.dev, developer.android.com).

## Intervals.icu API capabilities TriIQ may not use

### Takeaway
TriIQ already uses the high-value writes: events with external_id, wellness and settings. The cheapest gains left are bulk upsert of events, reading Intervals' own workout export formats, gear, and relying on Intervals' own push to Garmin, Wahoo and Zwift. Webhooks need a public HTTPS receiver, which does not fit a serverless app.

### Cited Findings
- Intervals.icu has a REST API with OAuth 2.0 and personal API key auth. Its webhooks cover activity uploads, calendar updates and athlete events. More than 200 third-party apps integrate with it. — [Intervals.icu open API](https://www.intervals.icu/features/open-api/) (via search summary)
- Webhooks are set up per OAuth app under /settings → "Manage App" by ticking event types. ACTIVITY_ANALYZED is sent after about a 60 s delay to merge multiple events. Activity webhooks are not sent for Strava-sourced activities. CALENDAR_EVENT_UPDATED and CALENDAR_EVENT_DELETED are legacy; use CALENDAR_UPDATED. — [Intervals.icu API Integration Cookbook](https://forum.intervals.icu/t/intervals-icu-api-integration-cookbook/80090) (via search summary)
- A user reported duplicate webhook deliveries even after returning 204. — [Webhooks / development thread](https://forum.intervals.icu/t/webhooks-develpment/125147) (via search summary)
- Rate limits apply per OAuth client and per API key, plus 10 calls/s per IP. — [Cookbook](https://forum.intervals.icu/t/intervals-icu-api-integration-cookbook/80090) (via search summary)
- Calendar writes need the `CALENDAR:WRITE` scope. Bulk endpoint: `POST /api/v1/athlete/{id}/events/bulk?upsert=true`, keyed on `external_id`. Athlete id `0` means the token's own athlete. — [Uploading planned workouts thread](https://forum.intervals.icu/t/uploading-planned-workouts-to-intervals-icu/63624) (via search summary)
- Workouts placed in the Intervals planner upload to Zwift automatically through Zwift's Training API integration. — [Zwift Insider](https://zwiftinsider.com/intervals-integration/)
- Intervals pushes planned workouts to Garmin, Wahoo, Zwift and TrainingPeaks Virtual. — [Project Chiang M-AI blog](https://nakmuaycoder.github.io/nakmuaycoder-r-d-lab/posts/project-chiang-m-ai/04-the-automation-warehouse/) (secondary); Wahoo push implemented per [forum thread](https://forum.intervals.icu/t/implemented-push-workout-to-wahoo/783?page=4)
- Open question in the forum: events created through the API with only `workout_doc` reportedly download as an empty FIT from the web UI, though the API download works. It is unclear whether `workout_doc` or the `description` text syntax feeds device sync. — [forum thread](https://forum.intervals.icu/t/events-created-via-api-with-workout-doc-the-web-download-produces-an-empty-fit-while-the-api-download-does-not-which-representation-feeds-device-sync/132326) (via search summary)
- The API can export planned workouts in other formats; `workout_doc` holds the native format. — [Downloading planned workouts thread](https://forum.intervals.icu/t/downloading-planned-workouts-from-the-api/93737) (via search summary)

### Inferences
- **Device push (high value, low effort):** TriIQ does not need Garmin, Wahoo or Zwift partner APIs. If its events use Intervals' text workout syntax in `description`, Intervals pushes them to the user's linked devices. Write structured sessions as description text, not only `workout_doc`, and add a live test that the event's FIT download is not empty. Tell users in the UI to enable "upload planned workouts" in their Intervals Garmin/Wahoo connection.
- **Bulk upsert:** Replacing per-session `createEvent` calls with `events/bulk?upsert=true` keyed on the existing `external_id` would cut calls when a whole plan is written or re-planned. It would help stay under the 10 req/s per-IP limit and make pending-write replay idempotent.
- **Webhooks:** Not feasible without a backend. Each OAuth app needs a public receiver URL. Keep polling or incremental sync.
- **Gear:** The unused gear API could support shoe and bike mileage and replacement reminders. Small effort, since the client is already generated.

### Gaps
- Could not fetch the official api-docs or cookbook text to confirm current webhook payloads, the full scope list, or which field device sync reads.
- No 2026 changelog for the Intervals API was found.

## Health Connect, Garmin, Wahoo, Strava

### Takeaway
Health Connect through the `health` package is the only new direct integration that is feasible and open to TriIQ now. It is Android-only, with a heavy toolchain bump and Play declaration work. Garmin and Wahoo partner APIs are gated (Garmin's is effectively closed to new applicants), and Strava's 2024 and 2026 terms make it a poor fit for an AI app. Reaching those platforms through Intervals.icu is the pragmatic route.

### Cited Findings
- **`health` 14.0.0** (published about mid-Nov 2026 by carp.dk) needs Dart 3.12+ and Flutter 3.44+. The Android example uses compileSdk 37, AGP 9.1.0+ and Gradle 9.3.1+. minSdk 26, but Health Connect needs Android 9+ (built into Android 14+, a Play app on 9–13). `MainActivity` must extend `FlutterFragmentActivity` or authorization returns false. The manifest needs a `queries` entry, a `ACTION_SHOW_PERMISSIONS_RATIONALE` intent filter, a `VIEW_PERMISSION_USAGE` privacy-policy activity-alias, and per-type `android.permission.health.*` permissions. — [pub.dev health](https://pub.dev/packages/health)
- Data types include `WORKOUT`, `WORKOUT_ROUTE`, `HEART_RATE_VARIABILITY_RMSSD` (Android), `RESTING_HEART_RATE`, `SLEEP_SESSION` and sleep stages, `DISTANCE_DELTA`, `SPEED` and `TOTAL_CALORIES_BURNED`. Reading other apps' routes needs `READ_EXERCISE_ROUTES`, which the user grants manually in Health Connect. — [pub.dev health](https://pub.dev/packages/health)
- Health Connect reads are limited by default to 30 days before the permission grant. Older history needs `READ_HEALTH_DATA_HISTORY`, and background reads need `READ_HEALTH_DATA_IN_BACKGROUND`. Both require Android 15, or Android 14 with SDK extension 13. — [pub.dev health](https://pub.dev/packages/health)
- An alternative package, `health_connector` 3.x, needs Flutter 3.35.7+, API 26+, Kotlin 2.1 / Java 17 and also `FlutterFragmentActivity`. — [pub.dev health_connector](https://pub.dev/packages/health_connector) (via search summary)
- **Play requirements for Health Connect:** comply with the User Data and sensitive-permissions policies, fill in the Data safety section, and complete the "Health apps" declaration form in Play Console. The form asks for the health features (e.g. "Activity and fitness") and a detailed justification for each data type. Request only what you need. The Play listing must link the same privacy policy that Health Connect shows. Re-declare whenever data types change; a new version may be reviewed again. Without approval, users see a "can't access Health Connect" dialog. — [developer.android.com: Declare access](https://developer.android.com/health-and-fitness/guides/health-connect/publish/declare-access)
- **Garmin:** The Training API, which pushes workouts and plans to the Connect calendar, is free for approved *business* developers, and Garmin must review each integration. — [Garmin Training API](https://developer.garmin.com/gc-developer-program/training-api). In 2026 the access form showed "Stay tuned" and new applications were not accepted. — [Garmin forum](https://forums.garmin.com/developer/connect-iq/f/discussion/436226/connect-developer-program-access-form-unavailable-anyone-got-through-recently/2044098); [the5krunner, Sep 2026](https://the5krunner.com/2026/09/14/garmin-developer-api-access-paused/); [Terra blog](https://tryterra.co/blog/garmin-connect-developer-program-pause)
- Garmin's **Personal API** (reported Oct 2026) lets a user create a key in Garmin Connect web. There is no approval step, and keys expire after 30 days to 1 year. The key is exchanged for OAuth2 tokens. Access is read-only: activities as JSON and .FIT, health data as JSON. It cannot push workouts, and the FAQ says it is "not intended for commercial applications serving multiple end users." — [Garmin Personal API](https://developer.garmin.com/gc-developer-program/personal/personal-api); [Personal FAQ](https://developer.garmin.com/gc-developer-program/personal/personal-faq/); [the5krunner](https://the5krunner.com/2026/10/22/garmin-personal-api/)
- **Wahoo Cloud API** (api.wahooligan.com) uses OAuth 2.0 with PKCE and covers profiles, workouts, summaries, FIT uploads, structured plans, routes and power zones. Apps go through an approval workflow from sandbox to production, and access is currently free under the Wahoo API Agreement. Webhooks need the `offline_data` scope. — [apis.io Wahoo](https://apis.io/providers/wahoo/); [Wahoo API agreement](https://au.wahoofitness.com/wahoo-api-agreement)
- **Strava, Nov 2024 terms:** an app may show a user's Strava data only to that user. The terms ban use of the data "for any model training related to artificial intelligence, machine learning or similar applications" and require an app design distinct from Strava's. — [DC Rainmaker](https://dcrainmaker.com/2024/11/stravas-changes-to-kill-off-apps.html); [road.cc](https://road.cc/content/news/strava-users-cant-publicly-share-data-third-party-apps-311329)
- **Strava, June 2026 changes:** Standard-tier developers need a paid Strava subscription (new developers from 1 Jun 2026, existing from 30 Jun 2026). Developers using API data "in AI models or similar applications" are told to stop and seek written guidance. From 1 Sep 2026 tokens go in headers and the base URL moves to `www.api-v3.strava.com`. Default limits stay at 200 requests per 15 min and 2,000 per day. — [Terra blog](https://tryterra.co/blog/strava-api-changes-2026); [heise](https://heise.de/-11315017); [Strava rate limits](https://developers.strava.com/docs/rate-limits/); [TechCrunch](https://techcrunch.com/2026/06/01/strava-declares-war-on-scrapers-ahead-of-ipo). Sources disagree on some details.
- Activity webhooks from Intervals.icu are not sent for Strava-sourced activities. — [Cookbook](https://forum.intervals.icu/t/intervals-icu-api-integration-cookbook/80090) (via search summary)

### Inferences
- **Health Connect (medium value, medium-to-high effort, Android only):** The main use is to read HRV (RMSSD), resting HR and sleep for users whose watch does not sync wellness to Intervals, and optionally to write completed sessions. Costs:
  - Moving to Flutter 3.44+, AGP 9, compileSdk 37 and `FlutterFragmentActivity`, which needs a regression check of existing plugins.
  - A hosted privacy policy, the Play declaration and the Data safety section.
  - Asking for only a few read types, which eases review.
  - Windows gets nothing from this.
- **Strava: do not integrate directly.** An AI trainer reasoning over Strava data falls under the "AI models or similar applications" wording, and the subscription requirement adds cost. Users can link Strava inside Intervals, but note that Intervals limits Strava-sourced data.
- **Garmin and Wahoo direct: deprioritise.** Garmin's Training API is closed to new applicants, and its Personal API is explicitly not for multi-user apps. Wahoo is open but needs app approval and OAuth with a client secret, which is awkward without a server (PKCE helps). Pushing through Intervals covers both.

### Gaps
- Could not confirm whether Play allows sending Health Connect data to user-chosen third-party LLM APIs (BYO key). The Health Connect policy page was not fetched. This needs checking before launch.
- No 2026 primary Strava text was fetched (the community hub was blocked).

## AI coaching best practices, evidence and EU AI Act

### Takeaway
Ground every plan in tool-retrieved data, and put hard deterministic guardrails outside the LLM (load ramp caps, red-flag escalation). Treat HRV-guided adjustments as modestly supported and ACWR as a weak, contested signal. Article 50 of the EU AI Act (in force since 2 Aug 2026) requires clear "you are talking to an AI" disclosure. A training coach is unlikely to be high-risk.

### Cited Findings
- Expert coaches rated ChatGPT-generated 6-week running plans. Quality rose with the detail the user supplied, but even the best plan had shortcomings in "progression control, individualized monitoring, injury risk management." The authors advise against using such plans without coach review. — [PMC10915606](https://pmc.ncbi.nlm.nih.gov/articles/PMC10915606); [JSSM 23-56](https://www.jssm.org/jssm-23-56.xml-Fulltext)
- A 2025 single-subject study of an LLM coaching a 9-week half-marathon build found gaps in safety, progression and in-the-moment feedback. Generalisability is limited. — [arXiv 2509.26593](https://arxiv.org/html/2509.26593v1)
- A 2025 BMC pilot had coaches compare AI-generated and human-made exercise plans for recreational athletes. — [PMC11908068](https://pmc.ncbi.nlm.nih.gov/articles/PMC11908068) (results not read in detail)
- **HRV-guided training:**
  - A 2021 meta-analysis found a medium effect on submaximal markers, a small non-significant effect on performance and VO2peak, and fewer non-responders. — [PMC8507742](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8507742/)
  - A 2020 meta-analysis found a small positive effect on VO2max (ES 0.402). — [PMC7663087](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC7663087/)
  - Protocols based on RMSSD outperformed those based on HF. — [MDPI 17/21/7999](https://mdpi.com/1660-4601/17/21/7999)
- **ACWR:**
  - Impellizzeri et al. (Sports Med 2021) showed that the injury association largely comes from statistical artefacts of the ratio and recommended dropping it. — [PMC7534938](https://pmc.ncbi.nlm.nih.gov/articles/PMC7534938)
  - An editorial calls the evidence controversial. — [Frontiers editorial](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8138569/)
- **EU AI Act Article 50:**
  - Transparency obligations apply from 2 Aug 2026. Providers must tell users they are interacting with an AI system. — [Cooley](https://www.cooley.com/news/insight/2026/2026-08-03-eu-ai-act-transparency-obligations-take-effect-2-august-2026); [artificialintelligenceact.eu](https://artificialintelligenceact.eu/transparency-rules-article-50/)
  - The Commission issued Article 50 guidelines in summer 2026. — [DLA Piper](https://www.dlapiper.com/insights/publications/2026/08/the-eus-new-guidelines-on-ai-transparency)
  - Sources conflict on whether the May 2026 AI Omnibus deferred machine-readable marking (Art. 50(2)) to 2 Dec 2026 for systems already on the market. — [Travers Smith](https://www.traverssmith.com/knowledge/knowledge-container/is-it-a-bot-eu-ai-act-transparency-rules-take-effect-2-august-2026/) vs other summaries

### Inferences
- **Grounding:**
  - Make the trainer fetch CTL/ATL/TSB, recent sessions, wellness and settings through tools before it proposes anything.
  - Have it cite the data it used, e.g. "HRV 7-day mean 12% below baseline."
  - Refuse plan changes when the needed data is missing.
- **Guardrails in code, not the prompt:**
  - Cap week-over-week load and ramp rate, e.g. CTL ramp per week. The exact thresholds are a product decision; no source above validates specific numbers.
  - Cap hard sessions per week.
  - Block intensity after illness or injury flags.
  - Escalate red-flag symptoms (chest pain, fainting) to a stop-and-see-a-doctor reply.
  - Validate LLM-proposed sessions against these rules before writing them to Intervals.
- **HRV use:** Rolling RMSSD against a personal baseline, with a smallest-worthwhile-change band, is reasonable for "adjust today's intensity" suggestions. Present it as a nudge, not a rule. Avoid presenting ACWR as an injury predictor.
- **Evaluation:** Build an offline eval set of synthetic athlete states (overreached, tapering, sick, missing data) with expected guardrail outcomes. Run it across Claude, OpenAI and Ollama, since local models may follow tool-calling and safety rules less reliably.
- **EU AI Act:** As provider of the chat UI, TriIQ should label the trainer as AI in the UI and on first use. A sports-training coach is not in the Annex III high-risk list as far as found, but this was not verified. Because users bring their own model keys, TriIQ is likely still the "provider" of the coaching system that users interact with.

### Gaps
- Found no 2024–2026 RCT or meta-analysis on HRV-guided triathlon training.
- Found no study validating LLM-coach injury outcomes.
- Found no source applying the AI Act to fitness coaches specifically.
- Found no confirmation of the Omnibus effect on Art. 50(2).

## Privacy-first crash reporting / analytics

### Takeaway
`sentry_flutter` (v9.25 / v10) works on Android and Windows and can point at a self-hosted Sentry, or at a Sentry-API-compatible server such as GlitchTip via DSN. Initialise it only after explicit opt-in and keep PII off. This is feasible with low effort.

### Cited Findings
- Sentry's Flutter SDK enables native crash reporting on Windows. In v10 the Windows default is Breakpad, with native reports uploaded after the next app restart; a build-time override keeps Crashpad. Setting `SENTRY_NATIVE_BACKEND` to empty disables native reporting. — [Sentry v9→v10 migration](https://docs.sentry.io/platforms/dart/guides/flutter/migration/v9-to-v10/); [Sentry troubleshooting](https://docs.sentry.io/platforms/flutter/troubleshooting); [Sentry blog: Flutter SDK 10](https://blog.sentry.io/flutter-sdk-10/)
- 9.24.0 added an `orgId` option for self-hosted or Relay setups where it cannot be parsed from the DSN. — [sentry_flutter changelog](https://pub.dev/packages/sentry_flutter/changelog)

### Inferences
- **Recommended setup:**
  - Off by default, with an opt-in toggle.
  - Call `SentryFlutter.init` only when the user has opted in.
  - `sendDefaultPii: false`.
  - A `beforeSend` hook that strips API keys, LLM prompts and health values.
  - No session replay and no performance tracing.
  - The DSN can be the user's own or the project's self-hosted instance.
- A lighter option is a local crash log plus "copy/share diagnostics." It needs no server and no consent flow.
- Product analytics conflicts with a privacy-first, no-server stance. If wanted, it should be opt-in and self-hosted (not researched).

### Gaps
- No source found on how GlitchTip handles native Windows minidumps (Breakpad/Crashpad); Dart-level exceptions are expected to work.
- Self-hosted analytics options (e.g. Aptabase, PostHog self-host) not researched.
