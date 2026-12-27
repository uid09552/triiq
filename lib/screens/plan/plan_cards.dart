part of 'plan_screen.dart';

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.knowledge,
    required this.onEdit,
  });

  final Goal? goal;
  final TrainingKnowledge? knowledge;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final goal = this.goal;
    final label = goal == null
        ? null
        : knowledge?.goals[goal.targetType]?.label ?? goal.targetType;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.planGoalTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    goal == null
                        ? l10n.planNoGoal
                        : l10n.planGoalSummary(
                            label!,
                            sportLabel(l10n, goal.sport),
                            goal.weekdays.length,
                            goal.weeklyHours.toStringAsFixed(1),
                          ),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (goal != null && goal.isTriathlon) ...[
                    const SizedBox(height: 4),
                    Text(
                      goal.brickEvery <= 0
                          ? l10n.planGoalBricksOff
                          : l10n.planGoalBricksOn(
                              goal.brickEvery == 1
                                  ? l10n.planGoalBrickWeekly
                                  : l10n.planGoalBrickSecond,
                              goal.raceDistance == null
                                  ? l10n.planGoalRaceDistanceNone
                                  : raceSpecLabel(
                                      l10n,
                                      RaceSpec.byId(goal.raceDistance!)!,
                                    ),
                            ),
                      key: const ValueKey('goal-bricks'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            TextButton(
              onPressed: onEdit,
              child: Text(goal == null ? l10n.planSetGoal : l10n.planEditGoal),
            ),
          ],
        ),
      ),
    );
  }
}

/// The load graph with its explanation: what 100% means and how to edit.
class _CurveCard extends StatelessWidget {
  const _CurveCard({
    required this.controller,
    required this.failure,
    required this.onChanged,
    required this.onEditGoal,
    required this.hold,
    required this.onRamp,
    required this.onHold,
    this.eventWeeksBeyond,
  });

  final LoadCurveController? controller;

  /// Weeks to an event more than one block away (no taper this block).
  final int? eventWeeksBeyond;
  final PlanFailure? failure;
  final VoidCallback onChanged;
  final VoidCallback? onEditGoal;
  final bool hold;
  final void Function(double ramp, {required bool save}) onRamp;
  final ValueChanged<bool> onHold;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final c = controller;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                l10n.planCurveTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            if (c == null) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  failure?.kind == PlanFailureKind.needsBaseline
                      ? l10n.planCurveNeedsBaseline
                      : failure?.kind == PlanFailureKind.notEnoughDays
                      ? l10n.planNotEnoughDays
                      : failure?.message ?? '',
                ),
              ),
              if (failure?.kind == PlanFailureKind.needsBaseline)
                TextButton(
                  onPressed: onEditGoal,
                  child: Text(l10n.planEditGoal),
                ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l10n.planCurveProposal(
                    (c.limits.rampCap * 100).round(),
                    c.limits.baseline.round(),
                  ),
                  style: muted,
                ),
              ),
              if (eventWeeksBeyond case final weeks?) ...[
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(l10n.planEventBeyondPlan(weeks), style: muted),
                ),
              ],
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l10n.planCurveRampValue((c.limits.rampCap * 100).round()),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Slider(
                key: const ValueKey('curve-ramp'),
                value: (c.limits.rampCap * 100).clamp(0, 15).toDouble(),
                max: 15,
                divisions: 15,
                label: '${(c.limits.rampCap * 100).round()}%',
                onChanged: (v) => onRamp(v / 100, save: false),
                onChangeEnd: (v) => onRamp(v / 100, save: true),
              ),
              SwitchListTile(
                key: const ValueKey('curve-hold'),
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                dense: true,
                title: Text(l10n.planCurveHold),
                subtitle: Text(l10n.planCurveHoldHelp, style: muted),
                value: hold,
                onChanged: onHold,
              ),
              LoadCurveEditor(controller: c, onChanged: onChanged),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                child: Text(l10n.planCurveHint, style: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One plan week: its targets and warnings, then its sessions as a
/// Monday-Sunday calendar row coloured by sport.
class _WeekCard extends StatelessWidget {
  const _WeekCard({
    required this.week,
    required this.actual,
    required this.multiSport,
    required this.rampCap,
  });

  final PlanWeek week;

  /// Completed load so far; `null` for a week that has not started.
  final int? actual;
  final bool multiSport;
  final double rampCap;

  bool get _isCurrent {
    final today = dateOnly(clockNow());
    return !today.isBefore(week.startDate) &&
        today.isBefore(week.startDate.add(const Duration(days: 7)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final planned = week.plannedLoad;
    final target = week.targetLoad.round();
    final share = week.lowShare;
    final limit = limitLabel(l10n, week.limit);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Card(
      shape: _isCurrent
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.primary, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.planWeekLabel(
                      week.index + 1,
                      phaseLabel(l10n, week.phase),
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_isCurrent)
                  Chip(
                    label: Text(l10n.planThisWeek),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              actual == null
                  ? l10n.planTargetPlanned(target, planned)
                  : l10n.planTargetVsActual(actual!, planned),
            ),
            if (week.factor != 1.0)
              Text(
                l10n.planCurveFactor((week.factor * 100).round()),
                style: muted,
              ),
            if (actual != null) ...[
              const SizedBox(height: 6),
              LinearProgressIndicator(
                value: planned == 0 ? 0 : (actual! / planned).clamp(0.0, 1.0),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
            if (multiSport) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final sport in Goal.triathlonSports)
                    if (week.loadBySport[sport] != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            activityTypeIcon(sport),
                            size: 16,
                            color: sportColor(sport, scheme),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            l10n.planWeekBySport(
                              sportLabel(l10n, sport),
                              week.loadBySport[sport]!,
                            ),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                ],
              ),
            ],
            if (week.strengthSessions.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    activityTypeIcon('WeightTraining'),
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      l10n.planWeekStrength(
                        week.strengthSessions.length,
                        week.strengthMinutes,
                      ),
                      key: ValueKey('plan-week-strength-${week.index}'),
                      style: muted,
                    ),
                  ),
                ],
              ),
            ],
            for (final brick in week.sessions.where(isBrickRun)) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    activityTypeIcon('Run'),
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      l10n.planWeekBrick(brick.minutes, switch (brickStageOf(
                        brick.templateId,
                      )) {
                        BrickStage.first => l10n.planBrickStageFirst,
                        BrickStage.specific => l10n.planBrickStageSpecific,
                        _ => l10n.planBrickStageBuild,
                      }),
                      key: ValueKey('plan-week-brick-${week.index}'),
                      style: muted,
                    ),
                  ),
                ],
              ),
            ],
            if (share != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(l10n.planEasyShare((share * 100).round()), style: muted),
                  if (week.outsideTolerance) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l10n.planOutside8020,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            for (final flag in week.warnings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        warningLabel(l10n, flag, rampCap),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            for (final note in week.notes)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(planNoteLabel(l10n, note), style: muted),
                    ),
                  ],
                ),
              ),
            if (limit != null) ...[
              const SizedBox(height: 4),
              Text(limit, style: muted),
            ],
            const SizedBox(height: 12),
            _WeekGrid(
              week: week,
              onOpen: (session) => _openSession(context, session),
            ),
          ],
        ),
      ),
    );
  }

  void _openSession(BuildContext context, PlanSession session) =>
      showPlanSessionSheetFor(context, session);
}

/// Seven day columns, Monday first, each with that day's sessions as
/// sport-coloured tiles (icon, minutes, TSS). Tap a tile for its steps.
class _WeekGrid extends StatelessWidget {
  const _WeekGrid({required this.week, required this.onOpen});

  final PlanWeek week;
  final ValueChanged<PlanSession> onOpen;

  List<Widget> _tiles(List<PlanSession> sessions, AppLocalizations l10n) => [
    for (final s in sessions)
      Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: _SessionTile(session: s, label: l10n, onTap: () => onOpen(s)),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final today = dateOnly(clockNow());

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var d = 0; d < 7; d++)
          Expanded(
            child: Builder(
              builder: (context) {
                final day = week.startDate.add(Duration(days: d));
                final sessions = week.sessions
                    .where((s) => dateOnly(s.date) == day)
                    .toList();
                final isToday = day == today;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                  child: Column(
                    children: [
                      Text(
                        DateFormat.E(locale).format(day),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: isToday ? FontWeight.w700 : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                      ),
                      Text(
                        '${day.day}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isToday ? scheme.primary : scheme.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (sessions.isEmpty)
                        Container(
                          height: 52,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: scheme.outlineVariant),
                          ),
                        ),
                      if (sessions.any(isBrickRun))
                        // The two halves of a brick are framed as one.
                        Container(
                          key: ValueKey('brick-${week.index}'),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: scheme.onSurfaceVariant),
                          ),
                          child: Column(children: _tiles(sessions, l10n)),
                        )
                      else
                        ..._tiles(sessions, l10n),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SessionTile extends StatelessWidget {
  const _SessionTile({
    required this.session,
    required this.label,
    required this.onTap,
  });

  final PlanSession session;
  final AppLocalizations label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = sportColor(session.sport, scheme);
    final small = theme.textTheme.labelSmall;
    final failed = session.status == PlanSessionStatus.failed;

    // Hold a tile to peek at the session's steps; a tap opens its sheet.
    return Peekable(
      width: 320,
      preview: (_) => PlanSessionPeek(session: session),
      child: Semantics(
        button: true,
        label:
            '${sportLabel(label, session.sport)}, ${session.name}, '
            '${label.planSessionMinutes(session.minutes, session.load)}, '
            '${session.shortDescription}',
        excludeSemantics: true,
        child: Material(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: color, width: 3)),
              ),
              padding: const EdgeInsets.fromLTRB(2, 4, 2, 4),
              child: Column(
                children: [
                  Icon(
                    failed
                        ? Icons.error_outline
                        : activityTypeIcon(session.sport),
                    size: 16,
                    color: failed ? scheme.error : color,
                  ),
                  Text(
                    '${session.minutes}′',
                    style: small?.copyWith(fontWeight: FontWeight.w700),
                    maxLines: 1,
                  ),
                  Text(
                    '${session.load}',
                    style: small?.copyWith(color: scheme.onSurfaceVariant),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The races the plan eases around, each with its taper to pick.
class _RacesCard extends StatelessWidget {
  const _RacesCard({
    required this.goal,
    required this.races,
    required this.onTaper,
  });

  final Goal goal;
  final List<SeasonRace> races;
  final void Function(SeasonRace race, int days)? onTaper;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      key: const ValueKey('plan-races'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.planRacesTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(l10n.planRacesHelp, style: muted),
            for (final race in races) ...[
              const SizedBox(height: 12),
              Text('${race.priority} · ${race.name}'),
              Text(
                DateFormat.MMMEd(l10n.localeName).format(race.date),
                style: muted,
              ),
              if (taperChoices(race.priority).isEmpty)
                Text(l10n.planRaceOpeners, style: muted)
              else ...[
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final days in taperChoices(race.priority))
                      ChoiceChip(
                        key: ValueKey('taper-${isoDate(race.date)}-$days'),
                        label: Text(
                          days == 0
                              ? l10n.planRaceNoTaper
                              : l10n.planRaceTaperDays(days),
                        ),
                        selected: taperDaysFor(goal, race) == days,
                        onSelected: onTaper == null
                            ? null
                            : (_) => onTaper!(race, days),
                      ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
