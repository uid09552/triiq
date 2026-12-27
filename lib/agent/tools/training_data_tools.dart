import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:langchain_core/tools.dart';

import '../../data/intervals_session.dart';
import '../../data/models/local_activity.dart';
import '../../data/models/local_event.dart';
import '../../data/models/local_wellness.dart';
import '../../evaluation/energy_balance.dart';
import '../../data/planned_items.dart';
import '../../data/repositories/activities_repository.dart';
import '../../data/repositories/events_repository.dart';
import '../../data/repositories/plans_repository.dart';
import '../../data/repositories/knowledge_library_repository.dart';
import '../../data/repositories/sync_state_repository.dart';
import '../../data/threshold_suggestions_service.dart';
import '../../data/repositories/wellness_repository.dart';
import '../../evaluation/readiness.dart';
import '../../evaluation/readiness_service.dart';
import '../../evaluation/weekly_review_summary.dart';
import '../../season/race_predictor.dart' show RaceSpec;
import '../../plan/adaptation_service.dart';
import '../../plan/brick_plan.dart';
import '../../data/sync/sync_service.dart';
import '../../evaluation/intensity.dart';
import '../../evaluation/performance_curves.dart';
import '../../plan/knowledge.dart';
import '../../plan/plan_engine.dart';
import '../../plan/plan_inputs.dart';
import '../../plan/plan_models.dart';
import '../../plan/plan_service.dart';
import '../../plan/strength.dart';
import '../../plan/swim_technique.dart';
import '../../util/dates.dart';
import '../knowledge_sections.dart';
import '../plan_proposals.dart';
import '../../evaluation/fatigue_warning_service.dart';
import '../agent_memory.dart';
import 'app_feature_tools.dart';
import 'plan_assistant_tools.dart';
import 'season_tools.dart';
import '../../util/clock.dart';
import '../../diagnostics/error_log.dart';

part 'training_data_tools_buckets.dart';
part 'training_data_tools_plans.dart';
part 'training_data_tools_reads.dart';
part 'training_data_tools_specs.dart';

/// The tools the training agent can call.
///
/// Every read goes through the local SQLite cache rather than Intervals.icu,
/// so a question costs no API calls and works offline; `sync_from_intervals`
/// goes out to the network when the agent decides the cache is missing what
/// it needs, and `get_performance_curve` fetches curves only when none are
/// cached or a newer activity made them stale.
///
/// Tool results are JSON strings. Nulls and empty collections are stripped
/// (see [_compact]) — with ~180 possible fields per activity, sending the
/// empty ones would cost more context than the data itself.
class TrainingDataTools {
  TrainingDataTools({
    IntervalsSession? session,
    WellnessRepository? wellnessRepository,
    ActivitiesRepository? activitiesRepository,
    EventsRepository? eventsRepository,
    PlansRepository? plansRepository,
    SyncStateRepository? syncStateRepository,
    SyncService? syncService,
    DateTime Function()? clock,
    Future<String> Function()? loadTrainingGuidance,
    KnowledgeLibraryRepository? knowledgeLibraryRepository,
    KnowledgeRepository? knowledgeRepository,
    GoalStore? goalStore,
    PlanInputsLoader? planInputs,
    PlanProposals? proposals,
    PerformanceCurvesRepository? performanceCurves,
    ReadinessService? readinessService,
    ThresholdSuggestionsService? thresholdSuggestions,
    AgentMemoryStore? memory,
    AppFeatureTools? appFeatures,
  }) : _appFeatures = appFeatures ?? AppFeatureTools(),
       _memory = memory ?? AgentMemoryStore.instance,
       _readinessOverride = readinessService,
       _thresholdSuggestions =
           thresholdSuggestions ?? ThresholdSuggestionsService(),
       _performanceCurves = performanceCurves ?? PerformanceCurvesRepository(),
       _knowledge = knowledgeRepository ?? KnowledgeRepository(),
       _goalStore = goalStore ?? GoalStore(),
       _planInputs =
           planInputs ??
           PlanInputsLoader(
             activities: activitiesRepository,
             wellness: wellnessRepository,
             syncState: syncStateRepository,
           ),
       _session = session ?? IntervalsSession.instance,
       _wellnessRepository = wellnessRepository ?? WellnessRepository(),
       _activitiesRepository = activitiesRepository ?? ActivitiesRepository(),
       _rawEvents = eventsRepository ?? EventsRepository(),
       _eventsRepository = PlannedItemsRepository(
         events: eventsRepository ?? EventsRepository(),
         plans: plansRepository ?? PlansRepository(),
       ),
       _plans = plansRepository ?? PlansRepository(),
       _proposals = proposals ?? PlanProposals.instance,
       _syncStateRepository = syncStateRepository ?? SyncStateRepository(),
       _syncService = syncService ?? SyncService(),
       _clock = clock ?? clockNow,
       _loadTrainingGuidance =
           loadTrainingGuidance ?? _loadTrainingGuidanceAsset,
       _knowledgeLibrary =
           knowledgeLibraryRepository ?? KnowledgeLibraryRepository();

  final AgentMemoryStore _memory;
  final AppFeatureTools _appFeatures;
  final IntervalsSession _session;
  final PerformanceCurvesRepository _performanceCurves;
  final WellnessRepository _wellnessRepository;
  final ActivitiesRepository _activitiesRepository;

  /// Planned items: the TriIQ plan plus, when copied, Intervals.icu events.
  final EventsRepository _rawEvents;
  final PlannedItemsRepository _eventsRepository;
  final SyncStateRepository _syncStateRepository;
  final SyncService _syncService;
  final DateTime Function() _clock;
  final Future<String> Function() _loadTrainingGuidance;
  final KnowledgeLibraryRepository _knowledgeLibrary;
  final ThresholdSuggestionsService _thresholdSuggestions;
  final KnowledgeRepository _knowledge;
  final GoalStore _goalStore;
  final PlanInputsLoader _planInputs;
  final PlansRepository _plans;
  final PlanProposals _proposals;
  final ReadinessService? _readinessOverride;

  /// Today's readiness by the same rules as the Today tile.
  late final ReadinessService _readiness =
      _readinessOverride ??
      ReadinessService(
        wellness: _wellnessRepository,
        knowledge: _knowledge,
        clock: _clock,
      );

  late final PlanService _planService = PlanService(
    knowledge: _knowledge,
    inputs: _planInputs,
    plans: _plans,
    activities: _activitiesRepository,
    goals: _goalStore,
  );

  /// Fitness forecast, race calendar, illness mode, race predictor, bricks.
  late final SeasonTools _seasonTools = SeasonTools(
    activities: _activitiesRepository,
  );

  /// Reading the plan and making proposals on it (no writes).
  late final PlanAssistantTools _planTools = PlanAssistantTools(
    service: _planService,
    proposals: _proposals,
    clock: _clock,
    events: _rawEvents,
  );

  /// The same adaptation rules Today runs, registering the same keyed
  /// proposals — so a card in the chat and on Today is one card.
  late final AdaptationService _adaptation = AdaptationService(
    plans: _plans,
    goals: _goalStore,
    activities: _activitiesRepository,
    readiness: _readiness,
    planService: _planService,
    proposals: _proposals,
    clock: _clock,
  );

  /// Scopes tracked by `SyncStateRepository`, in the order they're reported.
  static const _syncScopes = ['activities', 'wellness', 'events'];

  /// Guardrails on how much a single tool call can pull back. They exist to
  /// protect the context window, not the database: a year of activities is
  /// a trivial query and a ruinous prompt.
  static const _maxMetricDays = 400;
  static const _maxActivityDays = 400;
  static const _maxSummaryDays = 1500;
  static const _defaultActivityLimit = 50;
  static const _maxActivityLimit = 200;

  /// How zone times are folded into the three-domain model the training
  /// reference uses. Reported alongside any intensity figure so the model
  /// can qualify an answer built on it.
  static const intensityModelNote =
      'Zone times are folded into three domains: low = the two easiest '
      'zones (below the first threshold), moderate = the next two '
      '(threshold domain), high = everything above. Power zone times are '
      'preferred, then heart-rate, then pace.';

  /// Builds the tool set. Handed to the chat model as its tool specs and
  /// used by the agent loop to dispatch calls by name.
  List<Tool> build() => _buildTools();

  /// The cached range per scope, for the agent's runtime context block.
  Future<Map<String, String>> cachedRanges() async {
    final ranges = <String, String>{};
    for (final scope in _syncScopes) {
      final state = await _syncStateRepository.get(scope);
      if (state != null) {
        ranges[scope] = '${state.oldest} to ${state.newest}';
      }
    }
    return ranges;
  }

  // -------------------------------------------------------------- helpers

  Tool _tool({
    required String name,
    required String description,
    required Map<String, dynamic> schema,
    required Future<Map<String, dynamic>> Function(Map<String, dynamic> args)
    run,
  }) => Tool.fromFunction<Map<String, dynamic>, String>(
    name: name,
    description: description,
    inputJsonSchema: schema,
    getInputFromJson: (json) => json,
    func: (args) async => jsonEncode(await run(args)),
  );

  static Map<String, dynamic> _rangeProperties() => const {
    'start_date': {
      'type': 'string',
      'description': 'Inclusive first day, as YYYY-MM-DD.',
    },
    'end_date': {
      'type': 'string',
      'description': 'Inclusive last day, as YYYY-MM-DD.',
    },
  };

  static Map<String, dynamic> _rangeSchema() => {
    'type': 'object',
    'properties': _rangeProperties(),
    'required': ['start_date', 'end_date'],
  };

  /// Validates and normalises a `start_date`/`end_date` pair. Bad input is
  /// returned as an `error` string rather than thrown: the model can read a
  /// sentence and retry, which is cheaper than an exception it never sees.
  _Range _readRange(Map<String, dynamic> args, {required int maxDays}) {
    final start = _parseDate(args['start_date']);
    final end = _parseDate(args['end_date']);
    if (start == null || end == null) {
      return const _Range.invalid(
        'start_date and end_date are required, formatted YYYY-MM-DD.',
      );
    }
    if (end.isBefore(start)) {
      return const _Range.invalid('end_date must not be before start_date.');
    }
    if (end.difference(start).inDays + 1 > maxDays) {
      return _Range.invalid(
        'That range is longer than the $maxDays days this tool returns in '
        'one call. Ask for a shorter range, or use get_training_summary.',
      );
    }
    return _Range(_isoDate(start), _isoDate(end));
  }

  static DateTime? _parseDate(Object? value) {
    if (value is! String) return null;
    final text = value.trim();
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) return null;
    return DateTime.tryParse(text);
  }

  static Future<String> _loadTrainingGuidanceAsset() =>
      rootBundle.loadString('assets/knowledge/training-philosophy.md');

  /// Drops nulls and empty collections so tool output stays readable.
  static Map<String, dynamic> _compact(Map<String, dynamic> map) {
    final result = <String, dynamic>{};
    for (final entry in map.entries) {
      final value = entry.value;
      if (value == null) continue;
      if (value is Iterable && value.isEmpty) continue;
      if (value is Map && value.isEmpty) continue;
      if (value is String && value.isEmpty) continue;
      result[entry.key] = value;
    }
    return result;
  }

  static double? _asDouble(Object? value) =>
      value is num ? value.toDouble() : null;

  static num? _round(double? value) {
    if (value == null) return null;
    final rounded = (value * 10).roundToDouble() / 10;
    return rounded == rounded.roundToDouble() ? rounded.toInt() : rounded;
  }

  static String? _truncate(String? text, int max) {
    if (text == null || text.isEmpty) return null;
    return text.length <= max ? text : '${text.substring(0, max)}…[truncated]';
  }

  static String _isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static String _weekdayName(int weekday) => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ][weekday - 1];

  /// The Monday of the week [date] falls in, as an ISO day.
  static String _weekKey(String date) {
    final parsed = DateTime.parse(date);
    return _isoDate(parsed.subtract(Duration(days: parsed.weekday - 1)));
  }

  static String _monthKey(String date) => '${date.substring(0, 7)}-01';

  static String _maxIso(String? a, String b) =>
      a == null || b.compareTo(a) > 0 ? b : a;
}
