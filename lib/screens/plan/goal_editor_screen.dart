import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../plan/brick_plan.dart';
import '../../plan/knowledge.dart';
import '../../plan/plan_models.dart';
import '../../plan/plan_service.dart';
import '../../plan/swim_technique.dart';
import '../../season/race_predictor.dart';
import '../activities/activity_icons.dart';
import '../season/race_predictor_screen.dart' show raceSpecLabel;
import 'plan_labels.dart';
import '../../widgets/adaptive_choice.dart';
import '../today/technique_sets_screen.dart' show swimLevelLabel;
import '../../util/clock.dart';

/// Edits the training goal: what the block is for, which days are free and
/// how much time there is. Pops the saved [Goal], or nothing on back.
class GoalEditorScreen extends StatefulWidget {
  const GoalEditorScreen({
    super.key,
    required this.knowledge,
    this.initial,
    this.defaults = const PlanRules(
      weekPhases: [],
      weekMultipliers: [],
      maxWeeklyIncrease: 0.10,
      maxCtlRamp: 7,
      lowIntensityTarget: 0.8,
      lowIntensityTolerance: 0.05,
      minHistoryWeeks: 4,
    ),
  });

  final TrainingKnowledge knowledge;
  final Goal? initial;

  /// Shown as hints in the limit fields when the goal has no override.
  final PlanRules defaults;

  @override
  State<GoalEditorScreen> createState() => _GoalEditorScreenState();
}

class _GoalEditorScreenState extends State<GoalEditorScreen> {
  late String _target;
  late String _sport;
  late Set<int> _days;
  late double _hours;
  DateTime? _eventDate;

  /// `null` until the athlete moves the slider: the plan then follows the
  /// default (8 weeks or the weeks until the event).
  int? _weeks;
  late Map<String, int> _mix;

  /// Session mix in %; [_slotsTouched] tells a chosen mix from the template
  /// shown as a starting point (which stays `null` in the goal).
  late Map<String, int> _slots;
  bool _slotsTouched = false;
  late Map<String, int> _longDays;
  late Set<int> _intervalDays;
  int? _perDay;
  late int _strength;
  late int _brickEvery;
  String? _swimLevel;
  bool _brickTouched = false;

  /// Null = not set, only offered for a saved triathlon goal without one.
  String? _raceDistance;

  /// Follows the goal type until chosen.
  bool _distanceAuto = false;
  late Set<int> _strengthDays;
  final _baseline = TextEditingController();
  final _ramp = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    final goal = widget.initial;
    _target = goal?.targetType ?? widget.knowledge.goals.keys.first;
    _sport = goal?.sport ?? 'Run';
    _days = {...?goal?.weekdays};
    if (goal == null) _days = {2, 4, 6};
    _hours = goal?.weeklyHours ?? 6;
    _eventDate = goal?.eventDate;
    _weeks = goal?.weeks;
    _mix = {...?goal?.sportMix};
    if (_mix.isEmpty) _mix = {...Goal.defaultSportMix};
    final custom = goal?.slotShares;
    _slotsTouched = custom != null;
    _slots = custom != null ? {...custom} : _templateSlots(_target);
    _longDays = {...?goal?.longDays};
    _intervalDays = {...?goal?.intervalDays};
    _perDay = goal?.maxSessionsPerDay;
    // A new goal starts with one session; a saved one keeps its choice
    // (0 for goals saved before the option existed).
    _strength = goal?.strengthPerWeek ?? Goal.defaultStrengthPerWeek;
    _strengthDays = {...?goal?.strengthDays};
    _brickEvery = goal?.brickEvery ?? Goal.defaultBrickEvery;
    _raceDistance = goal?.raceDistance;
    _swimLevel = goal?.swimLevel;
    if (goal == null || (goal.sport != Goal.triathlon)) {
      _distanceAuto = true;
      _raceDistance = Goal.defaultRaceDistance(_target);
    }
    if (goal?.baselineWeeklyLoad != null) {
      _baseline.text = goal!.baselineWeeklyLoad!.round().toString();
    }
    if (goal?.maxCtlRamp != null) _ramp.text = goal!.maxCtlRamp.toString();
  }

  @override
  void dispose() {
    _baseline.dispose();
    _ramp.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = clockNow();
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? now.add(const Duration(days: 84)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  /// The goal type's template shares, in % on the 5% grid.
  Map<String, int> _templateSlots(String target) {
    final profile = widget.knowledge.goals[target];
    final result = {
      for (final k in Goal.slotKeys)
        k:
            ((profile?.slots[SessionSlot.values.byName(k)]?.share ?? 0) * 20)
                .round() *
            5,
    };
    // Rounding may leave the total off 100: give the difference to Z2.
    final total = result.values.fold(0, (a, b) => a + b);
    result['z2'] = result['z2']! + 100 - total;
    return result;
  }

  void _toggleDay(int day, bool on) {
    setState(() {
      if (on) {
        _days.add(day);
      } else {
        _days.remove(day);
        // A preference on a day that is no longer trained goes with it.
        _longDays.removeWhere((_, d) => d == day);
        _intervalDays.remove(day);
        _strengthDays.remove(day);
      }
    });
  }

  void _save() {
    final goal = Goal(
      targetType: _target,
      sport: _sport,
      weekdays: _days,
      weeklyHours: _hours,
      eventDate: _eventDate,
      baselineWeeklyLoad: double.tryParse(_baseline.text.replaceAll(',', '.')),
      // Set with the ramp slider on the Weekly load card.
      maxWeeklyIncrease: widget.initial?.maxWeeklyIncrease,
      maxCtlRamp: double.tryParse(_ramp.text.replaceAll(',', '.')),
      weeks: _weeks,
      sportMix: _mix,
      // The load graph's shape survives a goal edit; extra weeks start at
      // 100% and dropped weeks are cut off when the plan is drawn.
      loadFactors: widget.initial?.loadFactors ?? const [],
      holdEvery4th: widget.initial?.holdEvery4th ?? true,
      slotShares: _slotsTouched ? _slots : null,
      longDays: _longDays,
      intervalDays: _intervalDays,
      maxSessionsPerDay: _perDay,
      brickEvery: _sport == Goal.triathlon ? _brickEvery : 0,
      raceDistance: _sport == Goal.triathlon ? _raceDistance : null,
      swimLevel: _sport == Goal.triathlon ? _swimLevel : null,
      raceTaper: widget.initial?.raceTaper ?? const {},
      strengthPerWeek: _strength,
      strengthDays: _strength == 0 ? const {} : _strengthDays,
    ).withoutStalePreferences();
    final problem = goal.validate(today: clockNow());
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    Navigator.of(context).pop(goal);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final monday = DateTime(2024, 1, 1);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.planGoalTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.planGoalTarget, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            isExpanded: true,
            itemHeight: null,
            initialValue: _target,
            items: [
              for (final goal in widget.knowledge.goals.values)
                DropdownMenuItem(value: goal.id, child: Text(goal.label)),
            ],
            onChanged: (value) => setState(() {
              _target = value ?? _target;
              // A new goal type brings its template mix unless one was chosen.
              if (!_slotsTouched) _slots = _templateSlots(_target);
              if (_distanceAuto) {
                _raceDistance = Goal.defaultRaceDistance(_target);
              }
            }),
          ),
          const SizedBox(height: 20),
          Text(l10n.planGoalSport, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          AdaptiveChoice<String>(
            choiceKey: const ValueKey('goal-sport'),
            values: Goal.sports,
            label: (sport) => sportLabel(l10n, sport),
            selected: _sport,
            onSelected: (sport) => setState(() {
              _sport = sport;
              final saved = widget.initial;
              // A goal that wasn't a triathlon has no brick choice yet.
              if (_sport == Goal.triathlon &&
                  saved != null &&
                  saved.sport != Goal.triathlon &&
                  !_brickTouched) {
                _brickEvery = Goal.defaultBrickEvery;
              }
            }),
          ),
          if (_sport == Goal.triathlon) ...[
            const SizedBox(height: 20),
            _mixEditor(l10n, theme),
            if ((_mix['Swim'] ?? 0) > 0) ..._swimLevelEditor(l10n, theme),
            const SizedBox(height: 20),
            ..._brickEditor(l10n, theme),
          ],
          const SizedBox(height: 20),
          Text(l10n.planGoalDays, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var day = 1; day <= 7; day++)
                FilterChip(
                  label: Text(
                    DateFormat.E(locale)
                        .format(monday.add(Duration(days: day - 1))),
                  ),
                  selected: _days.contains(day),
                  onSelected: (on) => _toggleDay(day, on),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            l10n.planGoalHours(_hours.toStringAsFixed(1)),
            style: theme.textTheme.titleSmall,
          ),
          Slider(
            value: _hours,
            min: 2,
            max: 20,
            divisions: 36,
            label: _hours.toStringAsFixed(1),
            onChanged: (value) => setState(() => _hours = value),
          ),
          const SizedBox(height: 12),
          Text(l10n.planGoalEventDate, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              Flexible(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(
                    _eventDate == null
                        ? l10n.planGoalEventDate
                        : MaterialLocalizations.of(context)
                              .formatMediumDate(_eventDate!),
                  ),
                ),
              ),
              if (_eventDate != null)
                IconButton(
                  tooltip: l10n.planGoalClearDate,
                  onPressed: () => setState(() => _eventDate = null),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          const SizedBox(height: 20),
          _weeksEditor(l10n, theme),
          const SizedBox(height: 20),
          _slotsEditor(l10n, theme),
          const SizedBox(height: 20),
          _preferencesEditor(l10n, theme),
          const SizedBox(height: 20),
          _strengthEditor(l10n, theme),
          const SizedBox(height: 20),
          TextField(
            controller: _baseline,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.planGoalBaseline,
              helperText: l10n.planGoalBaselineHelp,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          Text(l10n.planGoalLimitsTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          TextField(
            controller: _ramp,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.planGoalMaxRamp,
              hintText: '${widget.defaults.maxCtlRamp}',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.planGoalLimitsNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: Text(l10n.planSaveButton)),
        ],
      ),
    );
  }

  List<Widget> _swimLevelEditor(AppLocalizations l10n, ThemeData theme) {
    final level = SwimLevel.values.asNameMap()[_swimLevel] ?? SwimLevel.basic;
    return [
      const SizedBox(height: 20),
      Text(l10n.swimLevelTitle, style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      AdaptiveChoice<SwimLevel>(
        choiceKey: const ValueKey('swim-level'),
        showSelectedIcon: false,
        values: SwimLevel.values,
        label: (l) => swimLevelLabel(l10n, l),
        selected: level,
        onSelected: (l) =>
            setState(() => _swimLevel = l == SwimLevel.basic ? null : l.name),
      ),
      const SizedBox(height: 4),
      Text(switch (level) {
        SwimLevel.basic => l10n.swimLevelBasicHelp,
        SwimLevel.advanced => l10n.swimLevelAdvancedHelp,
        SwimLevel.specialist => l10n.swimLevelSpecialistHelp,
      }, style: theme.textTheme.bodySmall),
    ];
  }

  List<Widget> _brickEditor(AppLocalizations l10n, ThemeData theme) {
    final distance = _raceDistance;
    final unsetAllowed =
        widget.initial?.sport == Goal.triathlon &&
        widget.initial?.raceDistance == null;
    return [
      Text(l10n.planGoalRaceDistance, style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(
        key: const ValueKey('race-distance'),
        isExpanded: true,
        itemHeight: null,
        initialValue: distance ?? '',
        items: [
          if (unsetAllowed)
            DropdownMenuItem(
              value: '',
              child: Text(l10n.planGoalRaceDistanceNone),
            ),
          for (final id in Goal.raceDistances)
            DropdownMenuItem(
              value: id,
              child: Text(raceSpecLabel(l10n, RaceSpec.byId(id)!)),
            ),
        ],
        onChanged: (value) => setState(() {
          _raceDistance = (value ?? '').isEmpty ? null : value;
          _distanceAuto = false;
        }),
      ),
      const SizedBox(height: 12),
      Text(l10n.planGoalBrickTitle, style: theme.textTheme.titleSmall),
      const SizedBox(height: 8),
      AdaptiveChoice<int>(
        choiceKey: const ValueKey('brick-every'),
        values: const [0, 2, 1],
        label: (every) => switch (every) {
          0 => l10n.planGoalBrickOff,
          2 => l10n.planGoalBrickSecond,
          _ => l10n.planGoalBrickWeekly,
        },
        selected: _brickEvery,
        onSelected: (every) => setState(() {
          _brickEvery = every;
          _brickTouched = true;
        }),
      ),
      const SizedBox(height: 4),
      Text(l10n.planGoalBrickHelp, style: theme.textTheme.bodySmall),
      if (_brickEvery > 0 && distance != null)
        Text(
          l10n.planGoalBrickDose(
            brickMinutes(distance, BrickStage.first),
            brickMinutes(distance, BrickStage.build),
            brickMinutes(distance, BrickStage.specific),
          ),
          key: const ValueKey('brick-dose'),
          style: theme.textTheme.bodySmall,
        ),
      if (_brickEvery > 0 && (_perDay ?? 2) == 1)
        Text(
          l10n.planGoalBrickNeedsTwo,
          key: const ValueKey('brick-needs-two'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
    ];
  }

  Widget _weeksEditor(AppLocalizations l10n, ThemeData theme) {
    final shown =
        _weeks ??
        Goal(
          targetType: _target,
          weekdays: _days,
          weeklyHours: _hours,
          eventDate: _eventDate,
        ).planWeeks(PlanService.defaultStart(clockNow()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.planGoalWeeks(shown),
                style: theme.textTheme.titleSmall,
              ),
            ),
            if (_weeks != null)
              TextButton(
                onPressed: () => setState(() => _weeks = null),
                child: Text(l10n.planGoalWeeksAuto),
              ),
          ],
        ),
        Slider(
          key: const ValueKey('goal-weeks'),
          value: shown.toDouble(),
          min: Goal.minWeeks.toDouble(),
          max: Goal.maxWeeks.toDouble(),
          divisions: Goal.maxWeeks - Goal.minWeeks,
          label: '$shown',
          onChanged: (value) => setState(() => _weeks = value.round()),
        ),
        if (_weeks == null)
          Text(
            l10n.planGoalWeeksDefault,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  /// A section title with its total, which moves below when both don't fit.
  Widget _totalHeader(ThemeData theme, String title, Widget total) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        total,
      ],
    ),
  );

  /// A share's label beside its slider; above it at large text.
  Widget _shareRow({
    Widget? icon,
    required String label,
    required double labelWidth,
    required Widget slider,
  }) {
    final lead = [
      if (icon != null) ...[icon, const SizedBox(width: 8)],
    ];
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ...lead,
              Expanded(child: Text(label)),
            ],
          ),
          slider,
        ],
      );
    }
    return Row(
      children: [
        ...lead,
        SizedBox(width: labelWidth, child: Text(label)),
        Expanded(child: slider),
      ],
    );
  }

  Widget _mixEditor(AppLocalizations l10n, ThemeData theme) {
    final scheme = theme.colorScheme;
    final total = Goal.triathlonSports.fold<int>(
      0,
      (sum, s) => sum + (_mix[s] ?? 0),
    );
    final ok = total == 100;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _totalHeader(
          theme,
          l10n.planGoalMixTitle,
          Text(
            l10n.planGoalMixTotal(total),
            key: const ValueKey('goal-mix-total'),
            style: theme.textTheme.titleSmall?.copyWith(
              color: ok ? scheme.primary : scheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final sport in Goal.triathlonSports)
          _shareRow(
            icon: Icon(
              activityTypeIcon(sport),
              color: sportColor(sport, scheme),
            ),
            labelWidth: 96,
            label: l10n.planGoalMixShare(
              sportLabel(l10n, sport),
              _mix[sport] ?? 0,
            ),
            slider: Slider(
              key: ValueKey('goal-mix-$sport'),
              value: (_mix[sport] ?? 0).toDouble(),
              max: 100,
              divisions: 20,
              activeColor: sportColor(sport, scheme),
              label: '${_mix[sport] ?? 0}%',
              onChanged: (value) => setState(() => _mix[sport] = value.round()),
            ),
          ),
      ],
    );
  }

  Widget _slotsEditor(AppLocalizations l10n, ThemeData theme) {
    final scheme = theme.colorScheme;
    final total = Goal.slotKeys.fold<int>(0, (s, k) => s + (_slots[k] ?? 0));
    String label(String k) => switch (k) {
      'z2' => l10n.slotZ2,
      'intervals' => l10n.slotIntervals,
      _ => l10n.slotLong,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _totalHeader(
          theme,
          l10n.planGoalSlotsTitle,
          Text(
            l10n.planGoalMixTotal(total),
            key: const ValueKey('goal-slots-total'),
            style: theme.textTheme.titleSmall?.copyWith(
              color: total == 100 ? scheme.primary : scheme.error,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        for (final k in Goal.slotKeys)
          _shareRow(
            labelWidth: 130,
            label: '${label(k)}: ${_slots[k] ?? 0}%',
            slider: Slider(
              key: ValueKey('goal-slot-$k'),
              value: (_slots[k] ?? 0).toDouble(),
              max: 100,
              divisions: 20,
              label: '${_slots[k] ?? 0}%',
              onChanged: (v) => setState(() {
                _slots[k] = v.round();
                _slotsTouched = true;
              }),
            ),
          ),
        if (_slotsTouched)
          TextButton(
            onPressed: () => setState(() {
              _slots = _templateSlots(_target);
              _slotsTouched = false;
            }),
            child: Text(l10n.planGoalSlotsReset),
          ),
      ],
    );
  }

  Widget _strengthEditor(AppLocalizations l10n, ThemeData theme) {
    final locale = Localizations.localeOf(context).toString();
    final monday = DateTime(2024, 1, 1);
    String dayName(int d) =>
        DateFormat.E(locale).format(monday.add(Duration(days: d - 1)));
    final days = _days.toList()..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(activityTypeIcon('WeightTraining'), size: 20),
            const SizedBox(width: 8),
            Text(l10n.planGoalStrengthTitle, style: theme.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: 8),
        SegmentedButton<int>(
          key: const ValueKey('strength-per-week'),
          segments: [
            for (var n = 0; n <= Goal.maxStrengthPerWeek; n++)
              ButtonSegment(value: n, label: Text('$n')),
          ],
          selected: {_strength},
          onSelectionChanged: (s) => setState(() => _strength = s.first),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.planGoalStrengthHelp,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (_strength > 0) ...[
          const SizedBox(height: 8),
          Text(l10n.planGoalStrengthDays),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final d in days)
                FilterChip(
                  key: ValueKey('strength-day-$d'),
                  label: Text(dayName(d)),
                  selected: _strengthDays.contains(d),
                  onSelected: (on) => setState(
                    () => on ? _strengthDays.add(d) : _strengthDays.remove(d),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _preferencesEditor(AppLocalizations l10n, ThemeData theme) {
    final locale = Localizations.localeOf(context).toString();
    final monday = DateTime(2024, 1, 1);
    String dayName(int d) =>
        DateFormat.E(locale).format(monday.add(Duration(days: d - 1)));
    final days = _days.toList()..sort();
    final longSports = _sport == Goal.triathlon
        ? const ['Ride', 'Run']
        : [_sport];
    final perDay = _perDay ?? (_sport == Goal.triathlon ? 2 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.planGoalPrefsTitle, style: theme.textTheme.titleSmall),
        for (final sport in longSports) ...[
          const SizedBox(height: 8),
          Text(l10n.planGoalLongDay(sportLabel(l10n, sport))),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: Text(l10n.planGoalAnyDay),
                selected: _longDays[sport] == null,
                onSelected: (_) => setState(() => _longDays.remove(sport)),
              ),
              for (final d in days)
                ChoiceChip(
                  key: ValueKey('long-day-$sport-$d'),
                  label: Text(dayName(d)),
                  selected: _longDays[sport] == d,
                  onSelected: (_) => setState(() => _longDays[sport] = d),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        Text(l10n.planGoalIntervalDays),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final d in days)
              FilterChip(
                key: ValueKey('interval-day-$d'),
                label: Text(dayName(d)),
                selected: _intervalDays.contains(d),
                onSelected: (on) => setState(
                  () => on ? _intervalDays.add(d) : _intervalDays.remove(d),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l10n.planGoalPerDay),
        const SizedBox(height: 4),
        SegmentedButton<int>(
          key: const ValueKey('per-day'),
          segments: const [
            ButtonSegment(value: 1, label: Text('1')),
            ButtonSegment(value: 2, label: Text('2')),
          ],
          selected: {perDay},
          onSelectionChanged: (s) => setState(() => _perDay = s.first),
        ),
      ],
    );
  }
}
