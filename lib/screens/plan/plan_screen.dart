import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../data/intervals_session.dart';
import '../../data/sync/auto_sync_service.dart';
import '../../data/sync/sync_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../navigation/shell_tab.dart';
import '../../plan/knowledge.dart';
import '../../plan/load_curve.dart';
import '../../plan/load_curve_controller.dart';
import '../../plan/plan_changes.dart';
import '../../plan/brick_plan.dart';
import '../../plan/plan_models.dart';
import '../../plan/race_plan.dart';
import '../../season/race_predictor.dart';
import '../../season/season_timeline.dart';
import '../../plan/plan_service.dart';
import '../../util/dates.dart';
import '../../widgets/charts/load_curve_editor.dart';
import '../../widgets/peek_cards.dart';
import '../../widgets/peekable.dart';
import '../activities/activity_icons.dart';
import '../profile/profile_screen.dart';
import '../season/race_predictor_screen.dart' show raceSpecLabel;
import 'goal_editor_screen.dart';
import 'plan_labels.dart';
import 'plan_session_sheet.dart';
import 'plan_take_flow.dart';
import '../../util/clock.dart';

part 'plan_cards.dart';

/// The training plan: the goal, the load graph, and the current block with
/// each week's target against what was actually done, its 80/20 split and a
/// Monday-Sunday calendar row.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key, this._service, SyncSettings? settings})
    : _settingsOverride = settings;

  final PlanService? _service;
  final SyncSettings? _settingsOverride;

  SyncSettings get _settings => _settingsOverride ?? SyncSettings.instance;

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  late final PlanService _service = widget._service ?? PlanService();

  Goal? _goal;
  List<SeasonRace> _races = const [];
  TrainingPlan? _plan;
  List<int?> _actuals = const [];
  TrainingKnowledge? _knowledge;
  bool _loading = true;
  bool _busy = false;

  /// The load graph for the current goal; `null` without a goal or while
  /// [_curveFailure] says why it can't be drawn.
  LoadCurveController? _curve;
  PlanFailure? _curveFailure;

  @override
  void initState() {
    super.initState();
    AutoSyncService.instance.addListener(_load);
    PlanChanges.instance.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    AutoSyncService.instance.removeListener(_load);
    PlanChanges.instance.removeListener(_load);
    _curve?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final goal = await _service.goals.load();
    final plan = await _service.plans.getCurrent();
    final knowledge = await _service.knowledge.load();
    final actuals = plan == null
        ? const <int?>[]
        : await _service.actualLoads(plan);
    final curve = goal == null ? null : await _service.curve(goal);
    final races = goal == null ? const <SeasonRace>[] : await _planRaces(goal);
    if (!mounted) return;
    setState(() {
      _goal = goal;
      _races = races;
      _plan = plan;
      _knowledge = knowledge;
      _actuals = actuals;
      _loading = false;
      _applyCurve(goal, curve);
    });
  }

  /// The other races the next plan would ease around.
  Future<List<SeasonRace>> _planRaces(Goal goal) async {
    final monday = PlanService.defaultStart(clockNow());
    final end = monday.add(Duration(days: 7 * goal.planWeeks(monday)));
    final today = dateOnly(clockNow());
    return [
      for (final r in secondaryRaces(goal, await _service.races(monday)))
        if (!r.date.isBefore(today) && r.date.isBefore(end)) r,
    ];
  }

  Future<void> _setTaper(SeasonRace race, int days) async {
    final goal = _goal;
    if (goal == null) return;
    final updated = goal.copyWith(
      raceTaper: {...goal.raceTaper, isoDate(race.date): days},
    );
    setState(() => _goal = updated);
    await _service.goals.save(updated);
  }

  /// Keeps one controller across reloads so a sync re-scales the curve
  /// without losing the athlete's selection or undo history.
  void _applyCurve(
    Goal? goal,
    ({CurveLimits? limits, PlanFailure? failure, int weeks})? curve,
  ) {
    final limits = curve?.limits;
    if (goal == null || limits == null) {
      _curve?.dispose();
      _curve = null;
      _curveFailure = curve?.failure;
      return;
    }
    _curveFailure = null;
    final existing = _curve;
    if (existing == null) {
      _curve = LoadCurveController(
        limits: limits,
        weeks: curve!.weeks,
        factors: goal.loadFactors,
      );
    } else {
      existing.update(limits: limits, weeks: curve!.weeks);
    }
  }

  /// Persists the graph's factors into the goal after each edit.
  Future<void> _saveCurve() async {
    final goal = _goal;
    final curve = _curve;
    if (goal == null || curve == null) return;
    final updated = goal.copyWith(loadFactors: curve.factors);
    _goal = updated;
    await _service.goals.save(updated);
  }

  /// Ramp slider / hold switch: redraw the proposal at once (each week
  /// keeps its share), and store it in the goal when [save].
  Future<void> _setProgression({
    double? ramp,
    bool? hold,
    bool save = true,
  }) async {
    final goal = _goal;
    if (goal == null) return;
    final updated = goal.copyWith(
      maxWeeklyIncrease: ramp,
      holdEvery4th: hold,
      loadFactors: _curve?.factors,
    );
    setState(() => _goal = updated);
    final curve = await _service.curve(updated);
    final limits = curve.limits;
    if (!mounted) return;
    if (limits != null) {
      setState(() => _curve?.update(limits: limits, weeks: curve.weeks));
    }
    if (save) await _service.goals.save(updated);
  }

  void _say(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _editGoal() async {
    final knowledge = _knowledge;
    if (knowledge == null) return;
    final goal = await Navigator.of(context).push<Goal>(
      MaterialPageRoute(
        builder: (_) => GoalEditorScreen(
          knowledge: knowledge,
          initial: _goal,
          defaults: knowledge.rules,
        ),
      ),
    );
    if (goal == null) return;
    await _service.goals.save(goal);
    await _load();
  }

  String _failureMessage(AppLocalizations l10n, PlanFailure failure) =>
      failure.kind == PlanFailureKind.notEnoughDays
      ? l10n.planNotEnoughDays
      : failure.message;

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context)!;
    var goal = _goal;
    if (goal == null) {
      await _editGoal();
      goal = _goal;
      if (goal == null) return;
    }

    // Generate exactly what the graph shows.
    final curve = _curve;
    if (curve != null) goal = goal.copyWith(loadFactors: curve.factors);

    setState(() => _busy = true);
    try {
      var result = await _service.generate(goal);
      if (result.failure?.kind == PlanFailureKind.needsBaseline) {
        if (!mounted) return;
        final baseline = await _askBaseline(result.failure!.message);
        if (baseline == null) return;
        goal = goal.copyWith(baselineWeeklyLoad: baseline);
        await _service.goals.save(goal);
        result = await _service.generate(goal);
      }
      final failure = result.failure;
      if (failure != null) {
        if (mounted) {
          _say(l10n.planGenerateFailed(_failureMessage(l10n, failure)));
        }
        return;
      }
      if (!mounted) return;
      setState(() => _busy = false);
      // Take as plan: saved locally, shown in the Calendar right away;
      // sending to Intervals.icu (when on) follows in the background.
      await previewAndTakePlan(
        context,
        service: _service,
        draft: result.plan!,
        replacing: _plan,
        settings: widget._settings,
        onTaking: () => setState(() => _busy = true),
      );
    } catch (error) {
      if (mounted) _say(l10n.planGenerateFailed('$error'));
    } finally {
      if (mounted) setState(() => _busy = false);
      await _load();
    }
  }

  Future<double?> _askBaseline(String message) {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    return showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.planNeedsBaselineTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(message),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.planBaselineDialogField,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(
                controller.text.replaceAll(',', '.'),
              );
              if (value != null && value > 0) {
                Navigator.of(context).pop(value);
              }
            },
            child: Text(l10n.planContinueButton),
          ),
        ],
      ),
    );
  }

  Future<void> _retryFailed() async {
    final plan = _plan;
    if (plan == null) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final outcome = await _service.retry(plan);
      if (mounted) _say(planWriteReportMessage(l10n, outcome.report));
    } catch (error) {
      if (mounted) _say(l10n.planGenerateFailed('$error'));
    } finally {
      if (mounted) setState(() => _busy = false);
      await _load();
    }
  }

  Future<void> _removeUpcoming() async {
    final plan = _plan;
    if (plan == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.planRemoveTitle),
        content: Text(l10n.planRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      final removed = await _service.removeUpcoming(plan);
      if (mounted) _say(l10n.planRemoved(removed));
    } catch (error) {
      if (mounted) _say(l10n.planGenerateFailed('$error'));
    } finally {
      if (mounted) setState(() => _busy = false);
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final plan = _plan;
    final knowledge = _knowledge;
    final failedCount =
        plan?.sessions
            .where((s) => s.status == PlanSessionStatus.failed)
            .length ??
        0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.trainingPlansTitle),
        actions: shellTabActions(context),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _GoalCard(
                  goal: _goal,
                  knowledge: knowledge,
                  onEdit: _busy ? null : _editGoal,
                ),
                if (_goal != null) ...[
                  const SizedBox(height: 12),
                  _CurveCard(
                    controller: _curve,
                    failure: _curveFailure,
                    onChanged: _saveCurve,
                    onEditGoal: _busy ? null : _editGoal,
                    hold: _goal!.holdEvery4th,
                    eventWeeksBeyond:
                        _goal!.eventBeyondPlan(
                          PlanService.defaultStart(clockNow()),
                        )
                        ? _goal!.weeksToEvent(
                            PlanService.defaultStart(clockNow()),
                          )
                        : null,
                    onRamp: (v, {required save}) =>
                        _setProgression(ramp: v, save: save),
                    onHold: (v) => _setProgression(hold: v),
                  ),
                ],
                if (knowledge != null && knowledge.warnings.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.planKnowledgeWarning,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                if (_goal != null && _races.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _RacesCard(
                    goal: _goal!,
                    races: _races,
                    onTaper: _busy ? null : _setTaper,
                  ),
                ],
                const SizedBox(height: 12),
                if (!IntervalsSession.instance.isConnected) ...[
                  Text(l10n.planNotConnected),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    ),
                    child: Text(l10n.openProfileButton),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: _busy ? null : _generate,
                      icon: _busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome_outlined),
                      label: Text(
                        plan == null ? l10n.planGenerate : l10n.planRegenerate,
                      ),
                    ),
                    if (failedCount > 0)
                      OutlinedButton(
                        onPressed: _busy ? null : _retryFailed,
                        child: Text(l10n.planRetryFailed(failedCount)),
                      ),
                    if (plan != null)
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _removeUpcoming,
                        icon: const Icon(Icons.delete_outline),
                        label: Text(l10n.planRemoveUpcoming),
                      ),
                  ],
                ),
                if (plan != null)
                  for (final week in plan.weeks)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: _WeekCard(
                        week: week,
                        actual: week.index < _actuals.length
                            ? _actuals[week.index]
                            : null,
                        multiSport: plan.sport == Goal.triathlon,
                        rampCap:
                            _goal?.maxWeeklyIncrease ??
                            knowledge?.rules.maxWeeklyIncrease ??
                            0.10,
                      ),
                    ),
              ],
            ),
    );
  }
}
