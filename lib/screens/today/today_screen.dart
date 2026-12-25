import 'dart:async';

import '../../plan/dedupe_planned.dart';

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../agent/chat_handoff.dart';
import '../../agent/llm_settings.dart';
import '../../agent/plan_proposals.dart';
import '../../data/gear.dart';
import '../../data/gear_service.dart';
import '../../data/intervals_session.dart';
import '../../data/models/local_activity.dart';
import '../../data/models/local_event.dart';
import '../../data/models/local_wellness.dart';
import '../../data/pending_deletes.dart';
import '../../data/planned_items.dart';
import '../../data/repositories/activities_repository.dart';
import '../../data/repositories/plans_repository.dart';
import '../../data/repositories/wellness_repository.dart';
import '../../data/sync/auto_sync_service.dart';
import '../../data/sync/sync_service.dart';
import '../../data/sync/sync_support.dart';
import '../../data/sync/sync_settings.dart';
import '../../data/threshold_suggestions_service.dart';
import '../../evaluation/fatigue_warning.dart';
import '../../evaluation/form_zone.dart';
import '../../evaluation/fatigue_warning_service.dart';
import '../../evaluation/readiness.dart';
import '../../evaluation/readiness_service.dart';
import '../../evaluation/readiness_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../plan/adaptation_service.dart';
import '../../plan/plan_changes.dart';
import '../../plan/plan_models.dart';
import '../../season/fitness_forecast.dart';
import '../../season/illness_mode.dart' show HealthPhase;
import '../../season/season_service.dart';
import '../../util/dates.dart';
import '../../util/intervals_links.dart';
import '../../widgets/athlete_avatar.dart';
import '../../widgets/main_navigation.dart';
import '../../widgets/peek_cards.dart';
import '../../widgets/peekable.dart';
import '../../widgets/pending_changes_card.dart';
import '../../widgets/section_card.dart';
import '../../widgets/stat_tile.dart';
import '../../widgets/sync_status_chip.dart';
import '../activities/activity_detail_screen.dart';
import '../activities/activity_icons.dart';
import '../activities/feel_dialog.dart';
import '../activities/planned_workout_detail_screen.dart';
import '../calendar/calendar_moves.dart';
import '../calendar/day_actions.dart';
import '../chat/ask_trainer.dart';
import '../chat/proposal_card.dart';
import '../plan/plan_labels.dart';
import '../plan/plan_session_sheet.dart';
import '../profile/profile_screen.dart';
import '../season/health_card.dart';
import '../settings/settings_screen.dart';
import '../settings/year_goals_settings.dart';
import '../statistics/threshold_suggestion_card.dart';
import 'athlete_detail_screen.dart';
import '../gear/gear_screen.dart';
import 'attention_stack.dart';
import 'customize_today_sheet.dart';
import 'fatigue_warning_card.dart';
import 'metric_history_screen.dart';
import 'race_week_header.dart';
import 'readiness_card.dart';
import 'readiness_explain_sheet.dart';
import 'this_week_card.dart';
import 'tile_details_sheet.dart';
import '../../widgets/hold_tip.dart';
import 'tile_metric.dart';
import 'tile_spark.dart';
import 'today_hero_card.dart';
import 'today_home_cards.dart';
import 'today_layout_settings.dart';
import 'train_now_screen.dart';
import 'tss_history_screen.dart';
import 'progress_card.dart';
import 'week_ribbon.dart';
import 'weekly_load_screen.dart';
import '../../util/clock.dart';
import '../../diagnostics/error_log.dart';

part 'today_screen_actions.dart';
part 'today_screen_tiles.dart';

/// From this content width Today lays its sections out in two columns.
const todayTwoColumnWidth = 900.0;

/// Days before a race from which Today switches to its race-week layout.
const raceWeekDays = 7;

/// Today: one hero card (status, readiness, today's session and one primary
/// action, tomorrow), what needs attention, this week, the load tiles,
/// today's activities.
///
/// Opening the screen (and any change to the Intervals.icu connection)
/// fetches the current week plus tomorrow if today isn't cached yet.
/// Pull-to-refresh always refetches. Display always reads from SQLite, so
/// the screen works offline once synced.
class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    this.wellnessRepository,
    this.activitiesRepository,
    this.plannedItems,
    this.readinessService,
    this.adaptationService,
    this.sparkLoader,
    this.goalStore,
    this.plansRepository,
    this.seasonService,
    this.fatigueWarningService,
    this.thresholdService,
    this.mover,
    this.clock,
  });

  /// Test seams; the app uses the defaults.
  final WellnessRepository? wellnessRepository;
  final ActivitiesRepository? activitiesRepository;
  final PlannedItemsRepository? plannedItems;
  final ReadinessService? readinessService;
  final AdaptationService? adaptationService;

  /// Test seam for the tiles' sparklines.
  final TileSparkLoader? sparkLoader;
  final GoalStore? goalStore;
  final PlansRepository? plansRepository;
  final SeasonService? seasonService;
  final FatigueWarningService? fatigueWarningService;
  final ThresholdSuggestionsService? thresholdService;

  /// Moves a session to tomorrow (the calendar's mover: plan rules, offline
  /// queue, undo).
  final CalendarMover? mover;
  final DateTime Function()? clock;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final _session = IntervalsSession.instance;
  final _layout = TodayLayoutSettings.instance;
  final _dismissals = AttentionDismissals.instance;
  final _syncService = SyncService();
  late final _wellnessRepository =
      widget.wellnessRepository ?? WellnessRepository();
  late final _activitiesRepository =
      widget.activitiesRepository ?? ActivitiesRepository();
  late final _eventsRepository =
      widget.plannedItems ?? PlannedItemsRepository();
  late final _readinessService =
      widget.readinessService ??
      ReadinessService(wellness: _wellnessRepository, clock: widget.clock);
  late final _adaptationService =
      widget.adaptationService ??
      AdaptationService(
        plans: widget.plansRepository,
        goals: widget.goalStore,
        activities: _activitiesRepository,
        readiness: _readinessService,
      );
  late final _seasonService =
      widget.seasonService ??
      SeasonService(
        planned: _eventsRepository.getRange,
        wellness: _wellnessRepository,
        goals: widget.goalStore,
        clock: widget.clock,
      );
  late final _mover = widget.mover ?? CalendarMover(clock: widget.clock);

  bool _loading = true;
  String? _error;
  LocalWellness? _wellness;

  /// The same record a week ago, so each load tile can show which way it is
  /// moving rather than a bare number.
  LocalWellness? _wellnessWeekAgo;
  ReadinessReport? _readiness;

  /// Suggested plan changes (missed sessions, week load, readiness).
  List<PlanProposal> _adjustments = const [];

  /// Days to the active plan's event (0 on the day), or `null`.
  int? _raceDays;

  /// The plan's phase this week (taper, race week), for the race-week
  /// header.
  String? _racePhase;
  SeasonSnapshot? _season;
  FatigueWarning? _fatigue;

  /// Threshold suggestions waiting (the card loads its own; this only says
  /// whether it belongs in the attention stack).
  int _thresholds = 0;
  List<DueReminder> _dueGear = const [];
  List<LocalActivity> _activities = const [];
  List<LocalActivity> _weekActivities = const [];

  /// The last four weeks (this one included) for the 80/20 distribution.
  List<LocalActivity> _recentActivities = const [];
  List<LocalEvent> _weekEvents = const [];
  List<LocalEvent> _todaysPlan = const [];
  List<LocalEvent> _tomorrowsPlan = const [];
  int _weekLoad = 0;
  int _weekPlannedLoad = 0;
  LocalActivity? _latest;
  List<LocalEvent> _upcoming = const [];

  DateTime get _now => (widget.clock ?? clockNow)();

  String get _today => isoDate(_now);

  String get _tomorrow => isoDate(_now.add(const Duration(days: 1)));

  @override
  void initState() {
    super.initState();
    _session.addListener(_load);
    _layout.addListener(_onLayoutChanged);
    _dismissals.addListener(_onLayoutChanged);
    ReadinessSettings.instance.addListener(_onReadinessSelection);
    YearGoalsSettings.instance.addListener(_onLayoutChanged);
    AutoSyncService.instance.addListener(_onCacheChanged);
    PlanChanges.instance.addListener(_onCacheChanged);
    PendingDeletes.instance.addListener(_onCacheChanged);
    SyncSettings.instance.addListener(_onCacheChanged);
    PlanProposals.instance.addListener(_onProposals);
    _dismissals.load();
    _load();
  }

  @override
  void dispose() {
    _session.removeListener(_load);
    _layout.removeListener(_onLayoutChanged);
    _dismissals.removeListener(_onLayoutChanged);
    ReadinessSettings.instance.removeListener(_onReadinessSelection);
    YearGoalsSettings.instance.removeListener(_onLayoutChanged);
    AutoSyncService.instance.removeListener(_onCacheChanged);
    PlanChanges.instance.removeListener(_onCacheChanged);
    PendingDeletes.instance.removeListener(_onCacheChanged);
    SyncSettings.instance.removeListener(_onCacheChanged);
    PlanProposals.instance.removeListener(_onProposals);
    super.dispose();
  }

  void _onLayoutChanged() {
    if (mounted) setState(() {});
  }

  /// Opening the screen or reconnecting: sync only if today is missing.
  Future<void> _load() => _refresh(force: false);

  /// Set while the pull-to-refresh gesture is running, so the cache-changed
  /// announcement it sends out doesn't bounce straight back as a second
  /// load of the data this screen just read.
  bool _refreshingFromGesture = false;

  void _onCacheChanged() {
    if (_refreshingFromGesture) return;
    _load();
  }

  /// Pull-to-refresh: [SyncService.refreshRange] decides whether that costs
  /// a fetch — it joins one already running instead of starting a second,
  /// skips it entirely within [SyncService.refreshMinGap] of the last one,
  /// and gives up waiting after [SyncService.refreshTimeout] — so the
  /// gesture is always cheap to repeat.
  Future<void> _refreshFromGesture() async {
    _refreshingFromGesture = true;
    try {
      final fetched = await _refresh(force: true);
      // Other tabs stay alive in the shell's `IndexedStack` and only reload
      // when something announces that the cache moved underneath them —
      // which a throttled-away refresh didn't.
      if (fetched) AutoSyncService.instance.notifyCacheChanged();
    } finally {
      _refreshingFromGesture = false;
    }
  }

  /// Reloads the screen, first refetching from Intervals.icu. Returns
  /// whether that fetch actually happened — [force] asks for one, the
  /// throttle can still say no.
  Future<bool> _refresh({required bool force}) async {
    setState(() {
      _loading = true;
      _error = null;
    });

    // A failed fetch shouldn't blank the screen: fall through to reading
    // whatever is already cached and surface the error alongside it.
    Object? syncError;
    var fetched = false;
    try {
      if (force) {
        fetched = await _syncService.refreshDayWindow();
      } else {
        await _syncService.syncTodayWindowIfMissing();
      }
    } catch (e) {
      syncError = e;
    }

    try {
      final (weekStart, weekEnd) = SyncService.todayWindow(_now);
      final wellness = await _wellnessRepository.getByDate(_today);
      final wellnessWeekAgo = await _wellnessRepository.getByDate(
        isoDate(_now.subtract(const Duration(days: 7))),
      );
      final activities = await _activitiesRepository.getByDate(_today);
      final todaysPlan = await _eventsRepository.getByDate(_today);
      final tomorrowsPlan = await _eventsRepository.getByDate(_tomorrow);
      final weekActivities = await _activitiesRepository.getRange(
        isoDate(weekStart),
        isoDate(weekEnd),
      );
      final recentActivities = await _activitiesRepository.getRange(
        isoDate(weekStart.subtract(const Duration(days: 21))),
        isoDate(weekEnd),
      );
      final weekEvents = await _eventsRepository.getRange(
        isoDate(weekStart),
        isoDate(weekEnd),
      );
      final lastTwoWeeks = await _activitiesRepository.getRange(
        isoDate(_now.subtract(const Duration(days: 13))),
        _today,
      );
      final nextWeek = await _eventsRepository.getRange(
        _tomorrow,
        isoDate(_now.add(const Duration(days: 7))),
      );
      if (!mounted) return fetched;
      setState(() {
        _latest = _mostRecent(lastTwoWeeks);
        _upcoming =
            (dedupePlanned(nextWeek).where((e) => e.isTraining).toList()
                  ..sort((a, b) => a.date.compareTo(b.date)))
                .take(3)
                .toList();
        _wellness = wellness;
        _wellnessWeekAgo = wellnessWeekAgo;
        _activities = activities;
        _weekActivities = weekActivities;
        _recentActivities = recentActivities;
        _weekEvents = dedupePlanned(weekEvents);
        _todaysPlan = dedupePlanned(todaysPlan)
            .where((e) => e.isTraining)
            .toList();
        _tomorrowsPlan = dedupePlanned(tomorrowsPlan)
            .where((e) => e.isTraining)
            .toList();
        _weekLoad = weekActivities.fold<int>(
          0,
          (sum, activity) => sum + (activity.trainingLoad ?? 0),
        );
        _weekPlannedLoad = _weekEvents
            .where((e) => e.isTraining)
            .fold<int>(0, (sum, event) => sum + (event.plannedLoad ?? 0));
        _error = syncError == null
            ? null
            : describeSyncError(AppLocalizations.of(context)!, syncError);
      });
    } catch (e) {
      if (!mounted) return fetched;
      setState(() {
        _error = describeSyncError(
          AppLocalizations.of(context)!,
          syncError ?? e,
        );
      });
    }
    // Independent of each other: a slow one never holds the others back.
    await Future.wait([
      _loadReadiness().then((_) => _loadAdjustments()),
      _loadRaceCountdown(),
      _loadSeason(),
    ]);
    // The rest of the attention stack, one after the other: they only add
    // cards and shouldn't compete with the hero for the database.
    await _loadFatigue();
    await _loadGear();
    await _loadThresholds();
    if (mounted) setState(() => _loading = false);
    return fetched;
  }

  static LocalActivity? _mostRecent(List<LocalActivity> activities) {
    String start(LocalActivity a) => '${a.raw['start_date_local'] ?? a.date}';
    LocalActivity? latest;
    for (final a in activities) {
      if (latest == null || start(a).compareTo(start(latest)) > 0) latest = a;
    }
    return latest;
  }

  Future<void> _loadRaceCountdown() async {
    try {
      final plan = await (widget.plansRepository ?? PlansRepository())
          .getCurrent();
      final goal = await (widget.goalStore ?? GoalStore()).load();
      final event = goal?.eventDate;
      final today = dateOnly(_now);
      int? days;
      String? phase;
      if (plan?.status == PlanStatus.active && event != null) {
        days = DateTime.utc(
          event.year,
          event.month,
          event.day,
        ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
        if (days < 0) days = null;
        for (final week in plan!.weeks) {
          final start = dateOnly(week.startDate);
          if (!today.isBefore(start) &&
              today.isBefore(start.add(const Duration(days: 7)))) {
            phase = week.phase;
          }
        }
      }
      if (mounted) {
        setState(() {
          _raceDays = days;
          _racePhase = phase;
        });
      }
    } catch (e) {
      debugPrint('TodayScreen: race countdown unavailable: $e');
    }
  }

  /// Illness / injury and the fitness forecast (race-day form).
  Future<void> _loadSeason() async {
    try {
      final s = await _seasonService.load(horizonDays: 60);
      if (mounted) setState(() => _season = s);
    } catch (e) {
      debugPrint('TodayScreen: season unavailable: $e');
    }
  }

  Future<void> _loadFatigue() async {
    final w = await loadVisibleFatigueWarning(
      service:
          widget.fatigueWarningService ??
          FatigueWarningService(wellness: _wellnessRepository),
      now: _now,
    );
    if (mounted) setState(() => _fatigue = w);
  }

  /// Service reminders that are due, from the gear as last synced; a
  /// connected app refreshes it in the background.
  Future<void> _loadGear() async {
    final service = GearService();
    void show(List<Gear> gear) {
      if (mounted) setState(() => _dueGear = dueReminders(gear, _now));
    }

    show(await service.cached());
    if (!service.isConnected) return;
    unawaited(
      service.refresh().then(
        show,
        onError: (Object e) => debugPrint('TodayScreen: no gear: $e'),
      ),
    );
  }

  /// A suggestion was applied, dismissed or went stale: the "Plan
  /// adjustments" card must come or go with it, not only its rows. After an
  /// apply the plan changed, so look for suggestions again.
  void _onProposals() {
    if (!mounted) return;
    final applied = _adjustments.any((p) => p.state == ProposalState.applied);
    setState(() {});
    if (applied) _loadAdjustments();
  }

  Future<void> _loadAdjustments() async {
    try {
      final adjustments = await _adaptationService.refresh();
      if (mounted) setState(() => _adjustments = adjustments);
    } catch (e) {
      debugPrint('TodayScreen: plan adjustments unavailable: $e');
    }
  }

  /// The athlete switched readiness signals on or off: rate again, and
  /// refresh the suggestions that depend on it.
  void _onReadinessSelection() {
    _loadReadiness().then((_) => _loadAdjustments());
  }

  /// Readiness after the rest of the screen, so a slow knowledge load or a
  /// bad wellness row only costs the readiness slot, never the load tiles.
  Future<void> _loadReadiness() async {
    try {
      final readiness = await _readinessService.load();
      if (mounted) setState(() => _readiness = readiness);
    } catch (e) {
      debugPrint('TodayScreen: readiness unavailable: $e');
      if (mounted) setState(() => _readiness = null);
    }
  }

  /// Shown only while it has suggestions; it reports back after a review
  /// or a dismissal, so the stack can drop it.
  Widget _thresholdSection() => ThresholdSuggestionsSection(
    key: const ValueKey('threshold-suggestions'),
    service: widget.thresholdService,
    bottomPadding: 0,
    onLoaded: (count) {
      if (mounted && count != _thresholds) {
        setState(() => _thresholds = count);
      }
    },
  );

  Future<void> _loadThresholds() async {
    try {
      final list =
          await (widget.thresholdService ?? ThresholdSuggestionsService())
              .load();
      if (mounted) setState(() => _thresholds = list.length);
    } catch (e) {
      debugPrint('TodayScreen: threshold suggestions unavailable: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final connected = _session.isConnected;
    final sick = _sick;
    final raceWeek = _raceWeek;

    final todaysLoad = _activities.isEmpty
        ? null
        : _activities.fold<int>(
            0,
            (sum, activity) => sum + (activity.trainingLoad ?? 0),
          );
    final todaysPlannedLoad = _todaysPlan.fold<int>(
      0,
      (sum, event) => sum + (event.plannedLoad ?? 0),
    );
    final attention = sick ? const <AttentionItem>[] : _attentionItems(l10n);

    List<Widget> sectionWidgets(TodaySection section) => switch (section) {
      TodaySection.hero => [
        const SizedBox(height: 12),
        TodayHeroCard(
          date: _now,
          connected: connected,
          loading: _loading,
          readiness: _readiness,
          todaysPlan: _todaysPlan,
          activities: _activities,
          tomorrowsPlan: _tomorrowsPlan,
          nextKeySession: _nextKeySession,
          health: _season?.health,
          fatigue: _score('fatigue'),
          soreness: _score('soreness'),
          statusChip: SyncStatusChip(),
          // The home cards already say these.
          showReadiness: !_layout.isVisible(TodaySection.weekGoals) || sick,
          showTomorrow: !_layout.isVisible(TodaySection.upcoming),
          onRefresh: _refreshFromGesture,
          onTrainNow: _trainNow,
          onSwapEasier: (e) => _trainNow(eventId: e.id),
          onFeel: _logFeel,
          onCustomize: () => showCustomizeTodaySheet(context, _layout),
          onOpenPlanned: _openPlanned,
          onOpenActivity: (a) => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ActivityDetailScreen(activity: a),
            ),
          ),
          onMoveToTomorrow: sick ? null : _moveToTomorrow,
          onAskTrainer: () => _askTrainerAboutToday(l10n),
          onOpenTomorrow: () => _tomorrowsPlan.isEmpty
              ? MainNavigation.instance.openCalendar(
                  dateOnly(_now).add(const Duration(days: 1)),
                )
              : _openPlanned(_tomorrowsPlan.first),
          onOpenIntervals: connected
              ? () => openInIntervals(context, 'calendar')
              : null,
          onExplainReadiness: _readiness == null
              ? null
              : () => showReadinessExplainSheet(context, _readiness!),
        ),
        if (sick && _season?.health != null) ...[
          const SizedBox(height: 12),
          HealthCard(
            status: _season!.health,
            changes: _season!.healthChanges,
            today: dateOnly(_season!.today),
            onChanged: _loadSeason,
          ),
        ],
        if (raceWeek) ...[
          const SizedBox(height: 12),
          RaceWeekHeader(
            days: _raceDays!,
            phase: _racePhase == null ? null : phaseLabel(l10n, _racePhase!),
            raceDayForm: _raceDayForm,
          ),
        ],
      ],
      TodaySection.weekGoals => [
        const SizedBox(height: 12),
        WeekGoalsCard(
          today: _now,
          weekActivities: _weekActivities,
          weekEvents: _weekEvents,
          readiness: _readiness,
          onExplainReadiness: _readiness == null
              ? null
              : () => showReadinessExplainSheet(context, _readiness!),
        ),
      ],
      TodaySection.latestActivity => [
        if (_latest case final latest?) ...[
          const SizedBox(height: 12),
          LatestActivityCard(
            activity: latest,
            today: _now,
            todayCount: _activities.length,
            onOpen: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ActivityDetailScreen(activity: latest),
              ),
            ),
          ),
        ],
      ],
      TodaySection.upcoming => [
        const SizedBox(height: 12),
        UpcomingCard(
          events: _upcoming,
          today: _now,
          onOpen: _openPlanned,
          onOpenCalendar: () => MainNavigation.instance.openCalendar(
            dateOnly(_now).add(const Duration(days: 1)),
          ),
        ),
      ],
      TodaySection.attention => [
        AttentionStack(items: attention, onDismiss: _dismissAttention),
      ],
      TodaySection.weekRibbon => [
        const SizedBox(height: 12),
        WeekRibbon(
          today: _now,
          activities: _weekActivities,
          events: _weekEvents,
        ),
      ],
      TodaySection.progress => [
        const SizedBox(height: 12),
        const ProgressCard(),
      ],
      TodaySection.thisWeek => [
        const SizedBox(height: 12),
        ThisWeekCard(
          weekActivities: _weekActivities,
          recentActivities: _recentActivities,
          weekLoad: _weekLoad,
          weekPlannedLoad: _weekPlannedLoad,
          sessionsPlanned: _weekEvents.where((e) => e.isTraining).length,
          collapsed: _layout.isCollapsed(TodaySection.thisWeek),
          onToggleCollapsed: () => _toggleFold(TodaySection.thisWeek),
        ),
      ],
      TodaySection.metrics => [
        const SizedBox(height: 12),
        _MetricTiles(
          todaysLoad: todaysLoad,
          todaysPlannedLoad: todaysPlannedLoad,
          weekLoad: _weekLoad,
          weekPlannedLoad: _weekPlannedLoad,
          wellness: _wellness,
          wellnessWeekAgo: _wellnessWeekAgo,
          sparkLoader: widget.sparkLoader,
          allTiles: _layout.allLoadTiles,
        ),
      ],
      TodaySection.activities => [
        if (_activities.isNotEmpty) ...[
          const SizedBox(height: 12),
          SectionCard(
            collapsed: _layout.isCollapsed(TodaySection.activities),
            onToggleCollapsed: () => _toggleFold(TodaySection.activities),
            icon: Icons.check_circle_outline,
            title: l10n.todaysActivities,
            child: _TodayActivities(activities: _activities),
          ),
        ],
      ],
      TodaySection.tomorrowsTraining => [
        const SizedBox(height: 12),
        SectionCard(
          collapsed: _layout.isCollapsed(TodaySection.tomorrowsTraining),
          onToggleCollapsed: () => _toggleFold(TodaySection.tomorrowsTraining),
          icon: Icons.event_outlined,
          title: l10n.tomorrowsTraining,
          child: _PlannedTraining(
            events: _tomorrowsPlan,
            // Hold or the visible button: the day's actions (propose,
            // add an event, delete the day's training — which asks first).
            onDayActions: () => showDayActions(
              context,
              _now.add(const Duration(days: 1)),
              _tomorrowsPlan,
              activities: const [],
            ),
            emptyLabel: connected
                ? l10n.nothingPlannedTomorrow
                : l10n.connectToSeePlan,
            maxVisible: 3,
          ),
        ),
      ],
      TodaySection.athlete => [
        const SizedBox(height: 12),
        SectionCard(
          collapsed: _layout.isCollapsed(TodaySection.athlete),
          onToggleCollapsed: () => _toggleFold(TodaySection.athlete),
          icon: Icons.person_outline,
          title: l10n.titleAthlete,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: connected
                ? const AthleteAvatar(size: 44, onSurface: true)
                : const Icon(Icons.link_off),
            title: Text(
              connected
                  ? (_session.athleteName ?? l10n.connectedLabel)
                  : l10n.notConnected,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Text(
              connected ? _describeAthlete(l10n) : l10n.connectInProfile,
            ),
            trailing: connected ? const Icon(Icons.chevron_right) : null,
            onTap: connected
                ? () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const AthleteDetailScreen(),
                    ),
                  )
                : null,
          ),
        ),
      ],
    };

    // A sick or injured day hides what is about training; race week puts
    // its header where the load tiles were.
    bool shown(TodaySection s) {
      if (!_layout.isVisible(s)) return false;
      if (sick) {
        return const {
          TodaySection.hero,
          TodaySection.activities,
          TodaySection.athlete,
          TodaySection.latestActivity,
        }.contains(s);
      }
      if (raceWeek && s == TodaySection.metrics) return false;
      return true;
    }

    final visible = contextualTodayOrder(
      [
        for (final section in _layout.order)
          if (shown(section)) section,
      ],
      _now,
      enabled: _layout.timeOfDayOrder,
    );
    // Hero hidden by the athlete: a sick day's plan and the race-week
    // header still have to show somewhere.
    final heroHidden = !visible.contains(TodaySection.hero);

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= todayTwoColumnWidth;
        return RefreshIndicator(
          onRefresh: _refreshFromGesture,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            children: [
              PendingChangesCard(),
              _SetupBanner(connected: connected),
              const HoldTipCard(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                SectionCard(
                  icon: Icons.error_outline,
                  title: l10n.syncFailed,
                  child: Text(
                    _error!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
              if (heroHidden && (sick || raceWeek))
                ...sectionWidgets(TodaySection.hero).skip(2),
              if (twoColumns)
                Row(
                  key: const ValueKey('today-two-columns'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final section in visible)
                            if (_primaryColumn.contains(section))
                              ...sectionWidgets(section),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final section in visible)
                            if (!_primaryColumn.contains(section))
                              ...sectionWidgets(section),
                        ],
                      ),
                    ),
                  ],
                )
              else
                for (final section in visible) ...sectionWidgets(section),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: () => showCustomizeTodaySheet(context, _layout),
                  icon: const Icon(Icons.tune),
                  label: Text(l10n.customizeTodayTitle),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// What to do today stays on the left on a wide window; figures, targets
  /// and the rest go on the right.
  static const _primaryColumn = {
    TodaySection.weekGoals,
    TodaySection.hero,
    TodaySection.attention,
    TodaySection.weekRibbon,
    TodaySection.tomorrowsTraining,
  };

  /// [setState] for the extensions in the part files, which may not call
  /// the protected member themselves.
  void _update(VoidCallback fn) => setState(fn);
}
