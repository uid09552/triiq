import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/pending_deletes.dart';
import '../../agent/chat_model_factory.dart';
import '../../agent/llm_settings.dart';
import '../../agent/training_agent.dart';
import '../../agent/training_detail.dart';
import '../../agent/usage.dart';
import '../../agent/workout_draft_parser.dart';
import '../../data/intervals_session.dart';
import '../../data/intervals_workout_service.dart';
import '../../data/models/local_event.dart';
import '../../data/planned_items.dart';
import '../../data/repositories/activities_repository.dart';
import '../../data/sync/auto_sync_service.dart';
import '../../data/sync/sync_service.dart';
import '../../data/sync/sync_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../plan/bodyweight_strength.dart';
import '../../plan/plan_actions.dart';
import '../../plan/plan_changes.dart';
import '../../util/calendar_export.dart';
import '../../util/dates.dart';
import '../../widgets/markdown_reply.dart';
import '../../widgets/workout_steps.dart';
import '../settings/settings_screen.dart';
import '../plan/plan_labels.dart';
import 'planned_session_card.dart';
import 'strength_target_chips.dart';
import '../../agent/ai_label.dart';
import '../../util/clock.dart';
import '../../diagnostics/error_log.dart';

enum _Intensity { recovery, endurance, intervals }

extension on _Intensity {
  String label(AppLocalizations l10n) => switch (this) {
    _Intensity.recovery => l10n.intensityRecovery,
    _Intensity.endurance => l10n.intensityEndurance,
    _Intensity.intervals => l10n.intensityIntervals,
  };

  IconData get icon => switch (this) {
    _Intensity.recovery => Icons.self_improvement_outlined,
    _Intensity.endurance => Icons.trending_flat_outlined,
    _Intensity.intervals => Icons.speed_outlined,
  };

  /// The wording handed to the agent — plain adjectives read more naturally
  /// in a sentence than the enum's UI label.
  String get promptWord => switch (this) {
    _Intensity.recovery => 'an easy recovery',
    _Intensity.endurance => 'a steady endurance',
    _Intensity.intervals => 'a high-intensity interval',
  };
}

const _sports = ['Run', 'Ride', 'Swim', bodyweightStrengthSport];

/// "Train now": pick a sport, duration and intensity, and let the training
/// agent propose a session — reusing [TrainingAgent] exactly as Chat does,
/// so the proposal is grounded in the athlete's actual last-7-days load
/// (TSS/CTL/ATL) via the same tools, not a canned template.
class TrainNowScreen extends StatefulWidget {
  const TrainNowScreen({
    super.key,
    this.plannedItems,
    this.planActions,
    this.today,
    this.agentFactory,
    this.workoutWriter,
    this.syncService,
    this.activities,
    this.initialEventId,
    this.initialSport,
    this.initialStrengthTargets,
  });

  /// The sport to start on (`Run`, `Ride`, `Swim` or `WeightTraining`);
  /// a planned session's presets still win.
  final String? initialSport;

  /// For strength: which sports it should carry over to.
  final Set<StrengthTarget>? initialStrengthTargets;

  /// Test seams; the app uses the defaults.
  final PlannedItemsRepository? plannedItems;
  final PlanActions? planActions;

  /// The day to plan for (default today): its planned sessions are shown
  /// and a created workout lands on it.
  final DateTime Function()? today;
  final TrainingAgent Function()? agentFactory;
  final PlannedWorkoutWriter? workoutWriter;
  final SyncService? syncService;
  final ActivitiesRepository? activities;

  /// The planned session to start on when the screen opens to change it.
  final String? initialEventId;

  /// Longest reference steps sent to the agent.
  static const maxReferenceSteps = 1500;

  /// The request for the agent. With [reference] — a session planned
  /// today — it asks for an alternative to it rather than a fresh session.
  @visibleForTesting
  static String buildPrompt({
    required String intensityWord,
    required String sport,
    required int minutes,
    String customPrompt = '',
    LocalEvent? reference,
    String loadContext = '',
    String? dayLabel,
    TrainingDetail detail = TrainingDetail.detailed,
    Set<StrengthTarget> strengthTargets = const {},
  }) {
    final ref = reference;
    var refText = '';
    if (ref != null) {
      var steps = (ref.description ?? '').trim();
      if (steps.length > maxReferenceSteps) {
        steps = '${steps.substring(0, maxReferenceSteps)} …';
      }
      final refMinutes = (ref.plannedTime ?? 0) ~/ 60;
      refText =
          '${dayLabel == null ? 'Today' : 'On $dayLabel'} I have this session planned: ${ref.type ?? 'a session'} '
          '"${ref.name ?? 'Planned session'}", $refMinutes min, about '
          '${ref.plannedLoad ?? 'unknown'} TSS'
          '${steps.isEmpty ? '' : ', steps:\n$steps\n'}. '
          'I want an alternative to do instead of it: aim for a similar '
          'training effect and load unless my recent load says otherwise, '
          'and say why. The alternative must last about $minutes minutes. ';
    }
    return '$refText'
        '${sport == bodyweightStrengthSport ? '${bodyweightStrengthRequest(strengthTargets, minutes)} It is for me to do ' : 'Propose $intensityWord $sport session lasting about '
                  '$minutes minutes for me to do '}'
        '${dayLabel == null ? 'right now' : 'on $dayLabel'}. Before proposing, check my '
        'training load from the last 7 days (TSS, CTL, ATL, ramp rate) with '
        'your tools and take it into account — back off the prescription if '
        "the data suggests I'm not recovered, and say so. "
        '${sessionFormatInstruction(detail, sport)}'
        '${loadContext.isEmpty ? '' : ' $loadContext Size the session so '
                  "today's total TSS (done + this session + other planned) and "
                  "tomorrow's planned TSS together stay a sensible progression: "
                  'back off when tomorrow is already hard or today is already '
                  'loaded, and mention it in the rationale.'}'
        '${sport == 'Swim' ? ' Vary the session: about one swim session in '
                  'three or four, build the main set around technique instead of '
                  'straight swimming — name a specific drill and/or piece of '
                  'equipment (paddles, pull buoy, fins) rather than just '
                  '"swim". Only do this when it fits the requested intensity and '
                  "duration, and don't force it into a hard interval session." : ''}'
        '${customPrompt.isEmpty ? '' : ' Additional instructions from me, '
                  'which take priority over the defaults above where they '
                  'conflict: "$customPrompt".'}';
  }

  @override
  State<TrainNowScreen> createState() => _TrainNowScreenState();
}

/// Whether a created proposal takes today's planned session's place.
enum _CreateMode { replace, add }

class _TrainNowScreenState extends State<TrainNowScreen> {
  final _settings = LlmSettings.instance;
  final _session = IntervalsSession.instance;
  late final PlannedWorkoutWriter _workoutService =
      widget.workoutWriter ?? IntervalsWorkoutService();
  late final _syncService = widget.syncService ?? SyncService();

  late String _sport = _sports.contains(widget.initialSport)
      ? widget.initialSport!
      : _sports.first;
  late double _durationMinutes = _sport == bodyweightStrengthSport ? 30 : 60;

  /// Strength only: the sports it should carry over to (at least one).
  late Set<StrengthTarget> _strengthTargets =
      widget.initialStrengthTargets?.isNotEmpty == true
      ? {...widget.initialStrengthTargets!}
      : {...StrengthTarget.values};

  bool get _isStrength => _sport == bodyweightStrengthSport;
  _Intensity _intensity = _Intensity.endurance;

  /// Short: one compact table. Detailed: named exercises and a full set
  /// description for every block.
  TrainingDetail _detail = TrainingDetail.detailed;

  /// Revealed by a separate button rather than always shown — most requests
  /// need nothing beyond sport/duration/intensity, so the field stays out of
  /// the way until asked for.
  bool _showCustomPrompt = false;
  final _customPromptController = TextEditingController();

  TrainingAgent? _agent;
  StreamSubscription<AgentEvent>? _subscription;
  String _reply = '';
  AgentReplyBuffer _replyBuffer = AgentReplyBuffer();

  /// What the agent is doing right now, when that is more specific than
  /// "thinking" — the tool it is running, or the note that one failed. Null
  /// means "no detail"; the spinner itself is driven by [_isBusy], so it
  /// keeps turning through the pauses between tool calls and while the final
  /// answer is still being written.
  String? _activity;
  String? _error;
  bool _requested = false;

  /// Set while the proposal is being turned into a structured workout and
  /// written to Intervals.icu — a separate flag from [_isBusy] so the
  /// proposal controls stay disabled for the whole round-trip.
  bool _publishing = false;

  bool get _isBusy => _subscription != null;

  late final _plannedItems = widget.plannedItems ?? PlannedItemsRepository();
  late final _planActions = widget.planActions ?? PlanActions();

  /// The day the session is for — today, or e.g. tomorrow when opened from
  /// a recovery hint.
  DateTime get _targetDay => (widget.today ?? clockNow)();

  /// Facts about the target day's and the next day's TSS, handed to the agent
  /// with every proposal. Empty until loaded.
  String _loadContext = '';

  /// Today's planned training, and which one an alternative is for.
  List<LocalEvent> _todays = const [];
  bool _todaysLoaded = false;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    PlanChanges.instance.addListener(_loadTodays);
    PendingDeletes.instance.addListener(_loadTodays);
    AutoSyncService.instance.addListener(_loadTodays);
    SyncSettings.instance.addListener(_loadTodays);
    _loadTodays();
  }

  @override
  void dispose() {
    PlanChanges.instance.removeListener(_loadTodays);
    PendingDeletes.instance.removeListener(_loadTodays);
    AutoSyncService.instance.removeListener(_loadTodays);
    SyncSettings.instance.removeListener(_loadTodays);
    _subscription?.cancel();
    _customPromptController.dispose();
    super.dispose();
  }

  void _propose() {
    // The button is hidden without a consented provider; this is the guard
    // for every other way in.
    if (_isBusy || !_settings.isConfigured) return;
    setState(() {
      _requested = true;
      _reply = '';
      _replyBuffer = AgentReplyBuffer();
      _error = null;
      _activity = null;
    });

    final agent = _agent ??= (widget.agentFactory ?? TrainingAgent.new)();
    try {
      _subscription = agent
          .send(_buildPrompt())
          .listen(
            _onEvent,
            onError: (Object error) => _finish(error: error),
            onDone: _finish,
            cancelOnError: true,
          );
    } on LlmNotConfiguredException catch (error) {
      _finish(error: error);
    }
    setState(() {});
  }

  String _buildPrompt() => TrainNowScreen.buildPrompt(
    detail: _detail,
    intensityWord: _intensity.promptWord,
    sport: _sport,
    minutes: _durationMinutes.round(),
    customPrompt: _customPromptController.text.trim(),
    reference: _reference,
    loadContext: _loadContext,
    dayLabel: _isTargetToday ? null : isoDate(_targetDay),
    strengthTargets: _strengthTargets,
  );

  bool get _isTargetToday => isoDate(_targetDay) == isoDate(clockNow());

  /// The session an alternative is asked for: the selected one of today's,
  /// or `null` when nothing is planned.
  LocalEvent? get _reference =>
      _todays.isEmpty ? null : _todays[_selected.clamp(0, _todays.length - 1)];

  Future<void> _loadTodays() async {
    final now = (widget.today ?? clockNow)();
    List<LocalEvent> items;
    try {
      items = (await _plannedItems.getByDate(
        isoDate(now),
      )).where((e) => e.isTraining).toList();
    } catch (error) {
      debugPrint('TrainNow: cannot read today\'s plan: $error');
      items = const [];
    }
    if (!mounted) return;
    final firstLoad = !_todaysLoaded;
    setState(() {
      _todays = items;
      _todaysLoaded = true;
      if (firstLoad && widget.initialEventId != null) {
        final i = items.indexWhere((e) => e.id == widget.initialEventId);
        if (i >= 0) _selected = i;
      }
      if (_selected >= items.length) _selected = 0;
    });
    _loadContext = await _buildLoadContext(now);
    if (!mounted) return;
    if (firstLoad && items.isNotEmpty) _applyPresets(items[_selected]);
  }

  /// "Done today / planned today / planned tomorrow" TSS as a sentence.
  Future<String> _buildLoadContext(DateTime day) async {
    try {
      final next = day.add(const Duration(days: 1));
      final done = await (widget.activities ?? ActivitiesRepository())
          .getByDate(isoDate(day));
      final doneTss = done.fold<int>(0, (s, a) => s + (a.trainingLoad ?? 0));
      final tomorrow = (await _plannedItems.getByDate(
        isoDate(next),
      )).where((e) => e.isTraining).toList();
      final tomorrowTss = tomorrow.fold<int>(
        0,
        (s, e) => s + (e.plannedLoad ?? 0),
      );
      final ref = _reference;
      final otherToday = _todays
          .where((e) => e != ref)
          .fold<int>(0, (s, e) => s + (e.plannedLoad ?? 0));
      return 'Known load: ${isoDate(day)} already done $doneTss TSS'
          '${otherToday > 0 ? ', other planned $otherToday TSS' : ''}; '
          '${isoDate(next)} planned: '
          '${tomorrow.isEmpty ? 'nothing' : '$tomorrowTss TSS '
                    '(${tomorrow.map((e) => e.name ?? e.type ?? 'session').join(', ')})'}.';
    } catch (error) {
      debugPrint('TrainNow: cannot read load context: $error');
      return '';
    }
  }

  /// Starts sport, duration and intensity from [e]; the athlete can still
  /// change them.
  void _applyPresets(LocalEvent e) {
    final type = (e.type ?? '').toLowerCase();
    final sport = type.contains('ride') || type.contains('bike')
        ? 'Ride'
        : type.contains('run')
        ? 'Run'
        : type.contains('swim')
        ? 'Swim'
        : type.contains('weight') || type.contains('strength')
        ? bodyweightStrengthSport
        : _sport;
    final minutes = (e.plannedTime ?? 0) / 60;
    final name = (e.name ?? '').toLowerCase();
    final intensity = e.planSessionSlot == 'intervals'
        ? _Intensity.intervals
        : name.contains('recovery') || name.contains('easy')
        ? _Intensity.recovery
        : e.planSessionSlot != null
        ? _Intensity.endurance
        : name.contains('interval') || name.contains('vo2')
        ? _Intensity.intervals
        : _Intensity.endurance;
    setState(() {
      _sport = sport;
      if (minutes > 0) {
        _durationMinutes = ((minutes / 15).round() * 15)
            .clamp(15, 180)
            .toDouble();
      }
      _intensity = intensity;
    });
  }

  void _select(int index) {
    if (index == _selected || _isBusy) return;
    setState(() => _selected = index);
    _applyPresets(_todays[index]);
    _buildLoadContext(_targetDay).then((c) => _loadContext = c);
  }

  void _onEvent(AgentEvent event) {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      if (_replyBuffer.apply(event)) _reply = _replyBuffer.text;
      switch (event) {
        case AgentTextDelta():
          _activity = null;
        case AgentToolStarted(:final name):
          _activity = _describeTool(l10n, name);
        case AgentToolFinished(:final name, :final failed):
          _activity = failed
              ? l10n.toolFailedSuffix(_describeTool(l10n, name))
              : null;
        case AgentModelAnswering() || AgentModelSwitched():
          // Folded into the reply text above.
          break;
        case AgentProposal() || AgentNavigation():
          // Train Now has no proposal or page cards; the chat does.
          break;
        case AgentUsage(:final usage):
          UsageLedger.instance.record(usage);
      }
    });
  }

  void _finish({Object? error}) {
    _subscription?.cancel();
    _subscription = null;
    setState(() {
      _activity = null;
      if (error != null) _error = '$error';
    });
  }

  /// Turns the proposal into a structured workout on the athlete's
  /// Intervals.icu calendar for today.
  ///
  /// Two steps, both of which the athlete can back out of: the agent is
  /// asked to re-express what it just proposed as JSON with the workout in
  /// Intervals.icu's step syntax, and the result is shown for confirmation
  /// before anything is written upstream.
  Future<void> _createInIntervals() async {
    if (_isBusy || _publishing) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _publishing = true);

    PlannedWorkoutDraft? draft;
    try {
      final structured = await _collectReply(
        workoutStructuringPromptFor(_detail),
      );
      draft = parseWorkoutDraft(
        structured,
        date: _targetDay,
        fallbackSport: _sport,
        fallbackName: _eventTitle(l10n),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _publishing = false);
      _showMessage('$error');
      return;
    }

    if (!mounted) return;
    setState(() => _publishing = false);
    // What the model wrote is labelled as such before it goes anywhere.
    final proposed = draft == null
        ? null
        : PlannedWorkoutDraft(
            name: draft.name,
            sport: draft.sport,
            description: withAiLabel(draft.description),
            date: draft.date,
            durationSeconds: draft.durationSeconds,
            load: draft.load,
            indoor: draft.indoor,
            tags: draft.tags,
            externalId: draft.externalId,
            startsAt: draft.startsAt,
          );
    if (proposed == null) {
      _showMessage(l10n.couldNotStructureWorkout);
      return;
    }

    final reference = _reference;
    final mode = await showModalBottomSheet<_CreateMode>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _WorkoutPreviewSheet(
        draft: proposed,
        replacing: reference,
        canAdd: _session.isConnected,
      ),
    );
    if (mode == null || !mounted) return;
    if (mode == _CreateMode.replace && reference != null) {
      await _replace(reference, proposed);
      return;
    }

    setState(() => _publishing = true);
    try {
      final event = await _workoutService.createPlannedWorkout(proposed);
      // Pull the new session straight back down so Today and Calendar show
      // it without waiting for the next background sync: the whole month it
      // landed in, which is what Calendar caches by, plus the Today window
      // when that reaches past the month's edge.
      try {
        await _syncService.syncMonth(proposed.date);
        final (windowStart, windowEnd) = SyncService.todayWindow();
        if (!_isSameMonth(windowStart, proposed.date) ||
            !_isSameMonth(windowEnd, proposed.date)) {
          await _syncService.syncTodayWindow();
        }
        AutoSyncService.instance.notifyCacheChanged();
      } catch (caughtError, caughtStack) {
        logCaught('train_now_screen', caughtError, caughtStack);
        // The workout is on Intervals.icu either way; the cache catches up
        // on the next sync.
      }
      if (!mounted) return;
      _showMessage(l10n.workoutCreated(event.name ?? proposed.name));
    } catch (error) {
      if (mounted) _showMessage(l10n.couldNotCreateWorkout('$error'));
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  /// Puts [draft] in [reference]'s place via [PlanActions], and says how
  /// that went — with **Undo** whenever the old session is gone and the new
  /// one is known, which puts the old one back exactly.
  Future<void> _replace(LocalEvent reference, PlannedWorkoutDraft draft) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _publishing = true);
    try {
      final result = await _planActions.replaceSessionTracked(reference, draft);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (result.outcome) {
            ReplaceOutcome.replaced => l10n.workoutReplaced(draft.name),
            ReplaceOutcome.replacedLocally => l10n.workoutReplacedLocal,
            ReplaceOutcome.bothExist => l10n.replaceBothExist,
            ReplaceOutcome.queued => l10n.replaceQueuedOffline,
          }),
          duration: Duration(seconds: result.canUndo ? 8 : 10),
          persist: false,
          action: result.canUndo
              ? SnackBarAction(
                  label: l10n.undoButton,
                  onPressed: () => _undoReplace(
                    result,
                    reference,
                    messenger: messenger,
                    l10n: l10n,
                  ),
                )
              : null,
        ),
      );
      await _loadTodays();
    } on ReplaceRefusedException catch (error) {
      if (!mounted) return;
      _showMessage(refusalLabel(l10n, error));
    } catch (error) {
      if (mounted) _showMessage(l10n.couldNotReplace('$error'));
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  /// Swaps the replacement in [result] back for [old], by id.
  Future<void> _undoReplace(
    ReplaceResult result,
    LocalEvent old, {
    required ScaffoldMessengerState messenger,
    required AppLocalizations l10n,
  }) async {
    try {
      await _planActions.undoReplace(result, old);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.replaceUndone(old.name ?? old.type ?? result.draft.sport),
          ),
        ),
      );
      if (mounted) await _loadTodays();
    } on ReplaceRefusedException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.couldNotUndo(refusalLabel(l10n, error)))),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.couldNotUndo('$error'))),
      );
    }
  }

  /// Whether the proposal can be created at all: in Intervals.icu when
  /// connected, or as a replacement of a plan session that lives only in
  /// TriIQ.
  bool get _canCreate {
    final ref = _reference;
    return _session.isConnected ||
        (ref != null && ref.isPlanSession && !ref.planSessionSent);
  }

  /// Runs one more turn of the same conversation and returns the whole
  /// reply — the streaming UI has nothing to show for a format conversion.
  Future<String> _collectReply(String prompt) async {
    final agent = _agent ??= (widget.agentFactory ?? TrainingAgent.new)();
    final buffer = AgentReplyBuffer();
    await for (final event in agent.send(prompt)) {
      buffer.apply(event);
    }
    return buffer.text;
  }

  void _showMessage(String message) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _addToCalendar() async {
    final l10n = AppLocalizations.of(context)!;
    final launched = await launchGoogleCalendarEvent(
      title: _eventTitle(l10n),
      description: _reply,
      start: _targetDay,
      duration: Duration(minutes: _durationMinutes.round()),
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.couldNotOpenGoogleCalendar)));
    }
  }

  String _eventTitle(AppLocalizations l10n) => _isStrength
      ? bodyweightStrengthName(_strengthTargets)
      : l10n.trainNowEventTitle(
          _intensity.label(l10n),
          _sportLabel(l10n, _sport),
        );

  static String _describeTool(AppLocalizations l10n, String name) =>
      switch (name) {
        'get_athlete_context' => l10n.trainNowToolChecking,
        'get_daily_metrics' => l10n.trainNowToolDailyLoad,
        'get_activities' => l10n.trainNowToolActivities,
        'get_planned_workouts' => l10n.trainNowToolPlanned,
        'get_training_summary' => l10n.trainNowToolSummary,
        'get_training_guidance' => l10n.trainNowToolGuidance,
        'sync_from_intervals' => l10n.trainNowToolSyncing,
        _ => l10n.toolRunningGeneric(name),
      };

  static String _sportLabel(AppLocalizations l10n, String sport) =>
      switch (sport) {
        'Run' => l10n.sportRun,
        'Ride' => l10n.sportRide,
        'Swim' => l10n.sportSwim,
        bodyweightStrengthSport => l10n.sportStrengthShort,
        _ => sport,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final configured = _settings.isConfigured;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.titleTrainNow)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_todays.isNotEmpty) ...[
            Text(l10n.plannedTodayTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (var i = 0; i < _todays.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PlannedSessionCard(
                  key: ValueKey('planned-today-$i'),
                  event: _todays[i],
                  selected: _todays.length > 1 && i == _selected,
                  onTap: _todays.length > 1 ? () => _select(i) : null,
                ),
              ),
            const SizedBox(height: 12),
          ],
          Text(l10n.sportLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<String>(
            key: const ValueKey('train-sport'),
            showSelectedIcon: false,
            segments: [
              for (final sport in _sports)
                ButtonSegment(
                  value: sport,
                  label: Text(_sportLabel(l10n, sport)),
                  icon: Icon(_sportIcon(sport)),
                ),
            ],
            selected: {_sport},
            onSelectionChanged: _isBusy
                ? null
                : (selection) => setState(() {
                    final wasStrength = _isStrength;
                    _sport = selection.first;
                    if (_isStrength && !wasStrength && _durationMinutes > 45) {
                      _durationMinutes = 30;
                    }
                  }),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.durationMinutes(_durationMinutes.round()),
            style: theme.textTheme.titleSmall,
          ),
          Slider(
            value: _durationMinutes,
            min: 15,
            max: 180,
            divisions: 11,
            label: l10n.minutesShort(_durationMinutes.round()),
            onChanged: _isBusy
                ? null
                : (value) => setState(() => _durationMinutes = value),
          ),
          const SizedBox(height: 12),
          if (_isStrength) ...[
            Text(l10n.strengthTargetsLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            StrengthTargetChips(
              selected: _strengthTargets,
              enabled: !_isBusy,
              onChanged: (s) => setState(() => _strengthTargets = s),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.strengthBodyweightHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ] else ...[
            Text(l10n.intensityLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<_Intensity>(
              segments: [
                for (final intensity in _Intensity.values)
                  ButtonSegment(
                    value: intensity,
                    label: Text(intensity.label(l10n)),
                    icon: Icon(intensity.icon),
                  ),
              ],
              selected: {_intensity},
              onSelectionChanged: _isBusy
                  ? null
                  : (selection) => setState(() => _intensity = selection.first),
            ),
          ],
          const SizedBox(height: 16),
          Text(l10n.trainDetailLabel, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<TrainingDetail>(
            key: const ValueKey('train-detail'),
            segments: [
              ButtonSegment(
                value: TrainingDetail.short,
                label: Text(l10n.trainDetailShort),
                icon: const Icon(Icons.short_text),
              ),
              ButtonSegment(
                value: TrainingDetail.detailed,
                label: Text(l10n.trainDetailDetailed),
                icon: const Icon(Icons.format_list_numbered),
              ),
            ],
            selected: {_detail},
            onSelectionChanged: _isBusy
                ? null
                : (selection) => setState(() => _detail = selection.first),
          ),
          const SizedBox(height: 4),
          Text(
            _detail == TrainingDetail.short
                ? l10n.trainDetailShortHint
                : l10n.trainDetailDetailedHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (!_showCustomPrompt)
            OutlinedButton.icon(
              onPressed: _isBusy
                  ? null
                  : () => setState(() => _showCustomPrompt = true),
              icon: const Icon(Icons.tune),
              label: Text(l10n.addCustomInstructions),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.customInstructionsLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  onPressed: _isBusy
                      ? null
                      : () => setState(() {
                          _showCustomPrompt = false;
                          _customPromptController.clear();
                        }),
                  tooltip: l10n.removeCustomInstructions,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            TextField(
              controller: _customPromptController,
              enabled: !_isBusy,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: l10n.customInstructionsHint,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 20),
          if (!configured) ...[
            Text(
              l10n.llmNeededForProposal,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      const SettingsGroupScreen(group: SettingsGroup.ai),
                ),
              ),
              child: Text(l10n.openSettingsButton),
            ),
          ] else
            FilledButton.icon(
              key: const ValueKey('train-now-main'),
              onPressed: _isBusy || _publishing ? null : _propose,
              icon: Icon(
                _todays.isNotEmpty ? Icons.swap_horiz : Icons.auto_awesome,
              ),
              label: Text(
                _requested
                    ? l10n.askAgain
                    : _todays.isNotEmpty
                    ? l10n.findAlternative
                    : l10n.proposeTraining,
              ),
            ),
          if (_requested) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isBusy)
                      Row(
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _activity ?? l10n.thinkingEllipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_isBusy && _reply.isNotEmpty)
                      const SizedBox(height: 12),
                    if (_error != null)
                      Text(_error!, style: TextStyle(color: colorScheme.error))
                    else if (_reply.isNotEmpty) ...[
                      MarkdownReply(text: _reply),
                      if (!_isBusy) ...[
                        const SizedBox(height: 16),
                        if (_publishing)
                          Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                l10n.preparingWorkout,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          )
                        else
                          Wrap(
                            spacing: 12,
                            runSpacing: 8,
                            children: [
                              FilledButton.tonalIcon(
                                onPressed: _canCreate
                                    ? _createInIntervals
                                    : null,
                                icon: const Icon(Icons.add_task_outlined),
                                label: Text(l10n.createInIntervals),
                              ),
                              OutlinedButton.icon(
                                onPressed: _addToCalendar,
                                icon: const Icon(Icons.event_outlined),
                                label: Text(l10n.addToGoogleCalendar),
                              ),
                            ],
                          ),
                        if (!_canCreate) ...[
                          const SizedBox(height: 8),
                          Text(
                            l10n.connectToCreateWorkout,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static bool _isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static IconData _sportIcon(String sport) => switch (sport) {
    'Run' => Icons.directions_run_outlined,
    'Ride' => Icons.directions_bike_outlined,
    'Swim' => Icons.pool_outlined,
    bodyweightStrengthSport => Icons.fitness_center,
    _ => Icons.sports_score_outlined,
  };
}

/// What is about to be written to Intervals.icu, shown before it is.
///
/// Creating a calendar entry in someone's training log is not undoable from
/// here, and the step syntax is the agent's work rather than the athlete's,
/// so the whole thing — name, targets and every line of the workout — is on
/// screen before the Create button is.
class _WorkoutPreviewSheet extends StatefulWidget {
  const _WorkoutPreviewSheet({
    required this.draft,
    this.replacing,
    this.canAdd = true,
  });

  final PlannedWorkoutDraft draft;

  /// Today's session the proposal is an alternative to; offers Replace /
  /// Add alongside when set.
  final LocalEvent? replacing;

  /// Whether adding a new workout (in Intervals.icu) is possible at all.
  final bool canAdd;

  @override
  State<_WorkoutPreviewSheet> createState() => _WorkoutPreviewSheetState();
}

class _WorkoutPreviewSheetState extends State<_WorkoutPreviewSheet> {
  late _CreateMode _mode = widget.replacing != null
      ? _CreateMode.replace
      : _CreateMode.add;

  PlannedWorkoutDraft get draft => widget.draft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final replacing = widget.replacing;

    final facts = <String>[
      draft.sport,
      if (draft.indoor) l10n.indoorLabel,
      if (draft.durationSeconds != null)
        '${(draft.durationSeconds! / 60).round()} min',
      if (draft.load != null) '${draft.load} ${l10n.tssSuffix}',
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.createInIntervals,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              draft.name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              facts.join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: WorkoutDescription(text: draft.description),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.workoutParsedByIntervals,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (replacing != null) ...[
              const SizedBox(height: 16),
              SegmentedButton<_CreateMode>(
                key: const ValueKey('create-mode'),
                segments: [
                  ButtonSegment(
                    value: _CreateMode.replace,
                    icon: const Icon(Icons.swap_horiz),
                    label: Text(l10n.replaceTodaySession),
                  ),
                  ButtonSegment(
                    value: _CreateMode.add,
                    enabled: widget.canAdd,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addAlongside),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              if (_mode == _CreateMode.replace) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.replacesSession(
                    replacing.name ?? l10n.plannedSessionFallback,
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelButton),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _mode == _CreateMode.add && !widget.canAdd
                      ? null
                      : () => Navigator.of(context).pop(_mode),
                  icon: const Icon(Icons.add_task_outlined),
                  label: Text(l10n.createButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
