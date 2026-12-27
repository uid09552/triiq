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
import '../../plan/knowledge.dart';
import '../../plan/plan_models.dart';
import '../../plan/swim_technique.dart';
import '../../util/calendar_export.dart';
import '../../util/dates.dart';
import '../../widgets/markdown_reply.dart';
import '../../widgets/workout_steps.dart';
import '../settings/settings_screen.dart';
import '../plan/plan_labels.dart';
import 'planned_session_card.dart';
import 'technique_sets_screen.dart';
import 'strength_target_chips.dart';
import '../../agent/ai_label.dart';
import '../../util/clock.dart';
import '../../diagnostics/error_log.dart';

part 'train_now_create.dart';
part 'train_now_preview_sheet.dart';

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
    this.goalStore,
    this.knowledge,
  });

  /// Test seams for the swim technique level and sets.
  final GoalStore? goalStore;
  final KnowledgeRepository? knowledge;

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
    String? swimLevel,
    List<String> swimDrills = const [],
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
        '${sport == 'Swim' && swimLevel != null ? ' I train technique at '
                  '$swimLevel level. When you build technique in, use these '
                  'drills by name: ${swimDrills.join(', ')}. Follow every drill '
                  'with normal swimming, and keep paddles under 300mtr.' : ''}'
        '${sport == 'Swim' && swimLevel == null ? ' Vary the session: about one swim session in '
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

  late final _knowledge = widget.knowledge ?? KnowledgeRepository();

  /// The goal's swim technique level and the drills that go with it.
  SwimLevel _swimLevel = SwimLevel.basic;
  List<String> _swimDrills = const [];

  Future<void> _loadSwimLevel() async {
    try {
      final goal = await (widget.goalStore ?? GoalStore()).load();
      final level = SwimLevel.values.asNameMap()[goal?.swimLevel];
      if (level == null || level == SwimLevel.basic) return;
      final knowledge = await _knowledge.load();
      if (!mounted) return;
      _swimLevel = level;
      _swimDrills = [
        for (final d in knowledge.drills.values)
          if (d.levels.contains(level)) d.step,
      ];
    } catch (error, stack) {
      logCaught('train_now_screen', error, stack);
    }
  }

  /// Read-through technique sets; the one taken goes through the same
  /// preview, replace / add and undo as a proposal.
  Future<void> _openTechniqueSets() async {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    final minutes = _durationMinutes < 30 ? 30 : _durationMinutes.round();
    final set = await Navigator.of(context).push<SwimSet>(
      MaterialPageRoute(
        builder: (_) => TechniqueSetsScreen(
          minutes: minutes,
          level: _swimLevel == SwimLevel.basic
              ? SwimLevel.advanced
              : _swimLevel,
          knowledge: _knowledge,
        ),
      ),
    );
    if (set == null || !mounted) return;
    if (!_canCreate) {
      _showMessage(l10n.connectToCreateWorkout);
      return;
    }
    final knowledge = await _knowledge.load();
    if (!mounted) return;
    await _confirmAndCreate(
      PlannedWorkoutDraft(
        name: set.text(language).name,
        sport: 'Swim',
        description: renderSwimSet(set, knowledge.drills, minutes).description,
        date: _targetDay,
        durationSeconds: minutes * 60,
        load: (minutes / 60 * 40).round(),
      ),
    );
  }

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
    _loadSwimLevel();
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
    swimLevel: _swimLevel == SwimLevel.basic ? null : _swimLevel.name,
    swimDrills: _swimDrills,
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
      items = (await _plannedItems.getByDate(isoDate(now)))
          .where((e) => e.isTraining)
          .toList();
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
      final tomorrow = (await _plannedItems.getByDate(isoDate(next)))
          .where((e) => e.isTraining)
          .toList();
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
          if (_sport == 'Swim') ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('technique-sets'),
              onPressed: _isBusy || _publishing ? null : _openTechniqueSets,
              icon: const Icon(Icons.pool_outlined),
              label: Text(l10n.techniqueSets),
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

  /// [setState] for the extensions in the part files, which may not call
  /// the protected member themselves.
  void _update(VoidCallback fn) => setState(fn);
}
