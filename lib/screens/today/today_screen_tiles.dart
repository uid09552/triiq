part of 'today_screen.dart';

/// The load metrics on Today, every one of them a way into its own history.
///
/// Six numbers in three rows rather than a scrolling wall: what today cost,
/// what the week has cost, and the four Intervals.icu figures that put both
/// in context. Each tile carries the comparison the number needs — today
/// against what was planned, CTL/ATL against the same day last week — and
/// opens the chart behind it on tap.
class _MetricTiles extends StatefulWidget {
  const _MetricTiles({
    required this.todaysLoad,
    required this.todaysPlannedLoad,
    required this.weekLoad,
    required this.weekPlannedLoad,
    required this.wellness,
    required this.wellnessWeekAgo,
    this.sparkLoader,
    this.allTiles = false,
  });

  final TileSparkLoader? sparkLoader;

  /// All six tiles (the athlete's choice in Customize Today); otherwise
  /// Fitness, Fatigue and Form with the rest behind "More metrics".
  final bool allTiles;
  final int? todaysLoad;
  final int todaysPlannedLoad;
  final int weekLoad;
  final int weekPlannedLoad;
  final LocalWellness? wellness;
  final LocalWellness? wellnessWeekAgo;

  @override
  State<_MetricTiles> createState() => _MetricTilesState();
}

class _MetricTilesState extends State<_MetricTiles> {
  Map<TileMetric, TileSpark> _spark = const {};
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    AutoSyncService.instance.addListener(_loadSpark);
    _loadSpark();
  }

  @override
  void didUpdateWidget(_MetricTiles old) {
    super.didUpdateWidget(old);
    // New numbers (a sync landed): redraw the charts from the same cache.
    if (old.weekLoad != widget.weekLoad ||
        old.todaysLoad != widget.todaysLoad ||
        old.wellness?.date != widget.wellness?.date ||
        old.wellness?.ctl != widget.wellness?.ctl) {
      _loadSpark();
    }
  }

  @override
  void dispose() {
    AutoSyncService.instance.removeListener(_loadSpark);
    super.dispose();
  }

  Future<void> _loadSpark() async {
    try {
      final spark = await (widget.sparkLoader ?? TileSparkLoader()).load();
      if (mounted) setState(() => _spark = spark);
    } catch (caughtError, caughtStack) {
      logCaught('today_screen', caughtError, caughtStack);
      // Sparklines are decoration: the tiles work without them.
    }
  }

  @override
  Widget build(BuildContext context) {
    final todaysLoad = widget.todaysLoad;
    final todaysPlannedLoad = widget.todaysPlannedLoad;
    final weekLoad = widget.weekLoad;
    final weekPlannedLoad = widget.weekPlannedLoad;
    final wellness = widget.wellness;
    final wellnessWeekAgo = widget.wellnessWeekAgo;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final ctl = wellness?.ctl;
    final atl = wellness?.atl;
    final form = ctl != null && atl != null ? ctl - atl : null;
    final formWeekAgo =
        wellnessWeekAgo?.ctl != null && wellnessWeekAgo?.atl != null
        ? wellnessWeekAgo!.ctl! - wellnessWeekAgo.atl!
        : null;

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    final tssToday = StatTile(
      label: l10n.tssToday,
      value: todaysLoad?.toString() ?? '—',
      subtitle: todaysPlannedLoad > 0
          ? l10n.ofPlanned(todaysPlannedLoad)
          : null,
      icon: Icons.bolt_outlined,
      color: colorScheme.primary,
      onTap: () => open(const TssHistoryScreen()),
      compact: true,
      sparkValues: _spark[TileMetric.tssToday]?.values,
      trend: _spark[TileMetric.tssToday]?.trend,
      hoverPreview: (_) => MetricPreview(
        metric: TileMetric.tssToday,
        color: colorScheme.primary,
      ),
      onLongPress: () => showTileDetailsSheet(
        context,
        metric: TileMetric.tssToday,
        label: l10n.tssToday,
        value: todaysLoad?.toString() ?? '—',
        color: colorScheme.primary,
        intervalsPath: 'fitness',
        onShowHistory: () => open(const TssHistoryScreen()),
      ),
    );
    final tssWeek = StatTile(
      // Actual load so far this week, against what the plan asks
      // for — the number that says "am I on track".
      label: l10n.tssWeek,
      value: weekLoad.toString(),
      subtitle: weekPlannedLoad > 0 ? l10n.ofPlanned(weekPlannedLoad) : null,
      icon: Icons.calendar_view_week_outlined,
      color: colorScheme.tertiary,
      onTap: () => open(const WeeklyLoadScreen()),
      compact: true,
      sparkValues: _spark[TileMetric.tssWeek]?.values,
      trend: _spark[TileMetric.tssWeek]?.trend,
      hoverPreview: (_) => MetricPreview(
        metric: TileMetric.tssWeek,
        color: colorScheme.tertiary,
      ),
      onLongPress: () => showTileDetailsSheet(
        context,
        metric: TileMetric.tssWeek,
        label: l10n.tssWeek,
        value: weekLoad.toString(),
        color: colorScheme.tertiary,
        intervalsPath: 'fitness',
        onShowHistory: () => open(const WeeklyLoadScreen()),
      ),
    );
    final ctlTile = StatTile(
      label: l10n.tileFitnessLabel,
      value: _format(ctl),
      infoTooltip: l10n.metricInfoTooltip(l10n.tileFitnessLabel),
      onInfo: () => showTileDetailsSheet(
        context,
        metric: TileMetric.ctl,
        label: l10n.tileFitnessLabel,
        value: _format(ctl),
        color: colorScheme.tertiary,
        intervalsPath: 'fitness',
        onShowHistory: () =>
            open(const MetricHistoryScreen(metric: LoadMetric.ctl)),
      ),
      subtitle: _delta(ctl, wellnessWeekAgo?.ctl),
      icon: Icons.trending_up,
      color: colorScheme.tertiary,
      onTap: () => open(const MetricHistoryScreen(metric: LoadMetric.ctl)),
      compact: true,
      sparkValues: _spark[TileMetric.ctl]?.values,
      trend: _spark[TileMetric.ctl]?.trend,
      hoverPreview: (_) =>
          MetricPreview(metric: TileMetric.ctl, color: colorScheme.tertiary),
      onLongPress: () => showTileDetailsSheet(
        context,
        metric: TileMetric.ctl,
        label: l10n.tileFitnessLabel,
        value: _format(ctl),
        color: colorScheme.tertiary,
        intervalsPath: 'fitness',
        onShowHistory: () =>
            open(const MetricHistoryScreen(metric: LoadMetric.ctl)),
      ),
    );
    final atlTile = StatTile(
      label: l10n.tileFatigueLabel,
      value: _format(atl),
      infoTooltip: l10n.metricInfoTooltip(l10n.tileFatigueLabel),
      onInfo: () => showTileDetailsSheet(
        context,
        metric: TileMetric.atl,
        label: l10n.tileFatigueLabel,
        value: _format(atl),
        color: colorScheme.secondary,
        intervalsPath: 'fitness',
        onShowHistory: () =>
            open(const MetricHistoryScreen(metric: LoadMetric.atl)),
      ),
      subtitle: _delta(atl, wellnessWeekAgo?.atl),
      icon: Icons.speed_outlined,
      color: colorScheme.secondary,
      onTap: () => open(const MetricHistoryScreen(metric: LoadMetric.atl)),
      compact: true,
      sparkValues: _spark[TileMetric.atl]?.values,
      trend: _spark[TileMetric.atl]?.trend,
      hoverPreview: (_) =>
          MetricPreview(metric: TileMetric.atl, color: colorScheme.secondary),
      onLongPress: () => showTileDetailsSheet(
        context,
        metric: TileMetric.atl,
        label: l10n.tileFatigueLabel,
        value: _format(atl),
        color: colorScheme.secondary,
        intervalsPath: 'fitness',
        onShowHistory: () =>
            open(const MetricHistoryScreen(metric: LoadMetric.atl)),
      ),
    );
    final formTile = StatTile(
      label: l10n.tileFormLabel,
      value: _format(form),
      infoTooltip: l10n.metricInfoTooltip(l10n.tileFormLabel),
      onInfo: () => showTileDetailsSheet(
        context,
        metric: TileMetric.form,
        label: l10n.tileFormLabel,
        value: _format(form),
        color: colorScheme.primary,
        intervalsPath: 'fitness',
        onShowHistory: () =>
            open(const MetricHistoryScreen(metric: LoadMetric.form)),
      ),
      subtitle: _formSubtitle(l10n, ctl, atl, _delta(form, formWeekAgo)),
      icon: Icons.balance_outlined,
      color: colorScheme.primary,
      onTap: () => open(const MetricHistoryScreen(metric: LoadMetric.form)),
      compact: true,
      sparkValues: _spark[TileMetric.form]?.values,
      trend: _spark[TileMetric.form]?.trend,
      hoverPreview: (_) =>
          MetricPreview(metric: TileMetric.form, color: colorScheme.primary),
      onLongPress: () => showTileDetailsSheet(
        context,
        metric: TileMetric.form,
        label: l10n.tileFormLabel,
        value: _format(form),
        color: colorScheme.primary,
        intervalsPath: 'fitness',
        onShowHistory: () =>
            open(const MetricHistoryScreen(metric: LoadMetric.form)),
      ),
    );
    final rampTile = StatTile(
      label: l10n.rampRateLabel,
      value: _format(wellness?.rampRate),
      subtitle: _delta(wellness?.rampRate, wellnessWeekAgo?.rampRate),
      icon: Icons.stacked_line_chart_outlined,
      color: colorScheme.secondary,
      onTap: () => open(const MetricHistoryScreen(metric: LoadMetric.rampRate)),
      compact: true,
      sparkValues: _spark[TileMetric.rampRate]?.values,
      trend: _spark[TileMetric.rampRate]?.trend,
      hoverPreview: (_) => MetricPreview(
        metric: TileMetric.rampRate,
        color: colorScheme.secondary,
      ),
      onLongPress: () => showTileDetailsSheet(
        context,
        metric: TileMetric.rampRate,
        label: l10n.rampRateLabel,
        value: _format(wellness?.rampRate),
        color: colorScheme.secondary,
        intervalsPath: 'fitness',
        onShowHistory: () =>
            open(const MetricHistoryScreen(metric: LoadMetric.rampRate)),
      ),
    );

    final all = _expanded || widget.allTiles;
    return Column(
      key: const ValueKey('load-tiles'),
      children: [
        if (all) ...[
          _TileRow(children: [tssToday, tssWeek]),
          const SizedBox(height: 6),
          _TileRow(children: [ctlTile, atlTile]),
          const SizedBox(height: 6),
          _TileRow(children: [formTile, rampTile]),
        ] else
          _TileRow(children: [ctlTile, atlTile, formTile]),
        if (!widget.allTiles)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('more-metrics'),
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              label: Text(
                _expanded ? l10n.todayFewerMetrics : l10n.todayMoreMetrics,
              ),
            ),
          ),
      ],
    );
  }

  static String _format(double? value) => value?.toStringAsFixed(1) ?? '—';

  /// Change since the same day last week, or `null` when either end is
  /// missing — a made-up baseline would be worse than no comparison.
  /// The form tile's line: its named zone, then the change on last week.
  static String? _formSubtitle(
    AppLocalizations l10n,
    double? ctl,
    double? atl,
    String? delta,
  ) {
    final state = switch (formZoneOf(ctl, atl)) {
      FormZone.transition => l10n.formStateTransition,
      FormZone.fresh => l10n.formStateFresh,
      FormZone.grey => l10n.formStateGrey,
      FormZone.optimal => l10n.formStateOptimal,
      FormZone.highRisk => l10n.formStateHighRisk,
      null => null,
    };
    if (state == null) return delta;
    return delta == null ? state : '$state · $delta';
  }

  static String? _delta(double? now, double? weekAgo) {
    if (now == null || weekAgo == null) return null;
    final delta = now - weekAgo;
    if (delta.abs() < 0.05) return '±0.0';
    return '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(1)}';
  }
}

/// Two equal-width tiles side by side, the layout unit Today's grid is
/// built from.
///
/// [IntrinsicHeight] so a tile with a comparison line under its label
/// doesn't leave the one next to it visibly shorter — `stretch` alone can't
/// do it inside a `ListView`, where the row's height is unbounded.
class _TileRow extends StatelessWidget {
  const _TileRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) const SizedBox(width: 6),
          Expanded(child: child),
        ],
      ],
    ),
  );
}

/// Points a not-yet-configured user at whichever setup step is still
/// missing — Intervals.icu connection, an LLM provider, or both — so a
/// first launch isn't a dead end of "not connected" labels with no next
/// step.
class _SetupBanner extends StatelessWidget {
  const _SetupBanner({required this.connected});

  final bool connected;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LlmSettings.instance,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context)!;
        final needsIntervals = !connected;
        final needsLlm = !LlmSettings.instance.isConfigured;
        if (!needsIntervals && !needsLlm) return const SizedBox.shrink();

        return SectionCard(
          icon: Icons.rocket_launch_outlined,
          title: l10n.finishSettingUp,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (needsIntervals)
                _SetupRow(
                  text: l10n.connectIntervalsPrompt,
                  buttonLabel: l10n.openProfileButton,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  ),
                ),
              if (needsIntervals && needsLlm) const SizedBox(height: 12),
              if (needsLlm)
                _SetupRow(
                  text: l10n.setupLlmPrompt,
                  buttonLabel: l10n.openSettingsButton,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const SettingsGroupScreen(group: SettingsGroup.ai),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({
    required this.text,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String text;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onPressed, child: Text(buttonLabel)),
      ],
    );
  }
}

/// Renders the planned sessions for one day, or why there are none.
class _PlannedTraining extends StatefulWidget {
  const _PlannedTraining({
    required this.events,
    required this.emptyLabel,
    this.onDayActions,
    this.maxVisible,
  });

  /// Show only this many sessions with a "Show all" link for the rest.
  final int? maxVisible;

  /// The day's actions menu: opened by a long press of the line or of any
  /// session, and by the visible button, so no action is gesture-only.
  final VoidCallback? onDayActions;
  final List<LocalEvent> events;
  final String emptyLabel;

  @override
  State<_PlannedTraining> createState() => _PlannedTrainingState();

  static String _describe(AppLocalizations l10n, LocalEvent event) {
    final parts = <String>[
      if (event.type != null) event.type!,
      if (event.indoor) l10n.indoorLabel,
      if (event.plannedTime != null) _formatDuration(event.plannedTime!),
      if (event.plannedDistance != null && event.plannedDistance! > 0)
        '${(event.plannedDistance! / 1000).toStringAsFixed(1)} km',
      if (event.plannedLoad != null) '${event.plannedLoad} ${l10n.tssSuffix}',
    ];
    return parts.isEmpty ? l10n.noTargetSet : parts.join(' · ');
  }

  static String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  }
}

class _PlannedTrainingState extends State<_PlannedTraining> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final events = widget.events;
    final onDayActions = widget.onDayActions;
    final emptyLabel = widget.emptyLabel;
    final cap = widget.maxVisible;
    final hidden = cap != null && !_showAll && events.length > cap
        ? events.length - cap
        : 0;
    final shown = hidden > 0 ? events.take(cap!).toList() : events;

    if (events.isEmpty) {
      final text = Text(
        emptyLabel,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
      if (onDayActions == null) return text;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const ValueKey('planned-empty'),
            onLongPress: onDayActions,
            child: SizedBox(width: double.infinity, child: text),
          ),
          TextButton.icon(
            key: const ValueKey('planned-empty-plan'),
            onPressed: onDayActions,
            icon: const Icon(Icons.add, size: 18),
            label: Text(l10n.todayPlanThisDay),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final event in shown) ...[
          if (event != shown.first) const Divider(height: 20),
          InkWell(
            onLongPress: onDayActions,
            onTap: () => event.isPlanSession
                ? showPlanSessionSheetForEvent(context, event)
                : Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlannedWorkoutDetailScreen(event: event),
                    ),
                  ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.name ?? event.type ?? l10n.plannedSessionFallback,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _PlannedTraining._describe(l10n, event),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ],
        if (hidden > 0)
          TextButton(
            key: const ValueKey('planned-show-all'),
            onPressed: () => setState(() => _showAll = true),
            child: Text(l10n.todayShowAllSessions(events.length)),
          ),
        if (onDayActions != null)
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              key: const ValueKey('planned-day-actions'),
              onPressed: onDayActions,
              tooltip: l10n.calDayActions,
              icon: const Icon(Icons.more_horiz),
            ),
          ),
      ],
    );
  }
}

/// Today's logged activities, tappable through to the full detail view.
class _TodayActivities extends StatelessWidget {
  const _TodayActivities({required this.activities});

  final List<LocalActivity> activities;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final activity in activities) ...[
          if (activity != activities.first) const Divider(height: 1),
          // Hold a row to peek at its key figures; a tap opens the activity.
          Peekable(
            preview: (_) => ActivityPeek(activity: activity),
            child: ListTile(
              key: ValueKey('today-activity-${activity.id}'),
              contentPadding: EdgeInsets.zero,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ActivityDetailScreen(activity: activity),
                ),
              ),
              leading: Icon(
                activityTypeIcon(activity.type),
                color: colorScheme.primary,
              ),
              title: Text(
                activity.name ?? activity.type ?? l10n.activityFallback,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: Text(
                [
                  if (activity.distance != null && activity.distance! > 0)
                    formatDistanceMeters(activity.distance!),
                  if (activity.movingTime != null && activity.movingTime! > 0)
                    formatDurationSecs(activity.movingTime!),
                  if (activity.trainingLoad != null)
                    '${activity.trainingLoad} ${l10n.tssSuffix}',
                ].join(' · '),
              ),
              trailing: const Icon(Icons.chevron_right),
            ),
          ),
        ],
      ],
    );
  }
}
