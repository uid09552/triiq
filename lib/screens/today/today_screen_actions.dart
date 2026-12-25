part of 'today_screen.dart';

/// Today's actions (log feel, move, ask the trainer) and the attention stack.
extension _TodayScreenActions on _TodayScreenState {
  int? _score(String key) {
    final w = _wellness != null && _wellness!.date == _today ? _wellness : null;
    final v = w?.raw[key];
    return v is num && v > 0 ? v.toInt() : null;
  }

  /// "How do I feel?": today's fatigue and soreness, prefilled with what is
  /// already logged for the day.
  Future<void> _logFeel() async {
    await showFeelDialog(
      context,
      date: _today,
      initialFatigue: _score('fatigue'),
      initialSoreness: _score('soreness'),
    );
  }

  void _trainNow({String? eventId}) => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => TrainNowScreen(initialEventId: eventId)),
  );

  /// A session's steps: the plan-session sheet for a TriIQ session, the
  /// planned-workout detail screen for an Intervals.icu one.
  void _openPlanned(LocalEvent event) => event.isPlanSession
      ? showPlanSessionSheetForEvent(context, event)
      : Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PlannedWorkoutDetailScreen(event: event),
          ),
        );

  /// The calendar's move: rule warnings on the snackbar, Undo moves it back.
  Future<void> _moveToTomorrow(LocalEvent event) {
    final byDate = <String, List<LocalEvent>>{};
    for (final e in [..._weekEvents, ..._tomorrowsPlan]) {
      final list = byDate.putIfAbsent(e.date, () => []);
      if (!list.any((x) => x.id == e.id)) list.add(e);
    }
    return moveWithUndo(
      context,
      _mover,
      event,
      dateOnly(_now).add(const Duration(days: 1)),
      eventsByDate: byDate,
    );
  }

  void _askTrainerAboutToday(AppLocalizations l10n) {
    final r = _readiness?.readiness;
    Map<String, Object?> session(LocalEvent e) => {
      'name': e.name ?? e.type,
      'type': e.type,
      'planned_minutes': e.plannedTime == null
          ? null
          : (e.plannedTime! / 60).round(),
      'planned_load': e.plannedLoad,
    };
    askTrainer(
      context,
      ChatTopic(
        title: l10n.heroAskTrainerTopic,
        context: jsonEncode({
          'date': _today,
          'readiness': r == null || r.dataState == ReadinessDataState.noData
              ? null
              : {
                  'level': r.level.name,
                  'data': r.dataState.name,
                  'reasons': [for (final s in r.reasons) s.kind.name],
                },
          'today_planned': [for (final e in _todaysPlan) session(e)],
          'today_done': [
            for (final a in _activities)
              {
                'name': a.name ?? a.type,
                'type': a.type,
                'minutes': ((a.movingTime ?? 0) / 60).round(),
                'load': a.trainingLoad,
              },
          ],
          'tomorrow_planned': [for (final e in _tomorrowsPlan) session(e)],
          'note':
              'Call get_readiness and get_plan_adjustments for details '
              'before advising.',
        }),
        draft: l10n.heroAskTrainerDraft,
      ),
    );
  }

  /// An illness or injury that is still on (not the return ramp).
  bool get _sick => _season?.health?.phase == HealthPhase.affected;

  bool get _raceWeek {
    final days = _raceDays;
    return days != null && days <= raceWeekDays;
  }

  /// On a day with nothing planned: the next hard session of the week.
  LocalEvent? get _nextKeySession {
    for (final e in _weekEvents) {
      if (e.date.compareTo(_today) > 0 && e.isTraining && isHardSession(e)) {
        return e;
      }
    }
    return null;
  }

  double? get _raceDayForm {
    final days = _raceDays;
    final season = _season;
    if (days == null || season == null) return null;
    final day = forecastOn(
      season.forecast,
      dateOnly(_now).add(Duration(days: days)),
    );
    return day?.form;
  }

  void _dismissAttention(AttentionKind kind) => _dismissals.dismiss(kind, _now);

  List<AttentionItem> _attentionItems(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;
    bool open(AttentionKind kind) => !_dismissals.isDismissed(kind, _now);
    final season = _season;
    return [
      // The return-to-training ramp after an illness; while still sick the
      // card sits right under the hero instead.
      if (season?.health != null && !_sick && open(AttentionKind.health))
        AttentionItem(
          kind: AttentionKind.health,
          priority: 0,
          child: HealthCard(
            status: season!.health,
            changes: season.healthChanges,
            today: dateOnly(season.today),
            onChanged: _loadSeason,
          ),
        ),
      if (_fatigue case final w? when open(AttentionKind.fatigue))
        AttentionItem(
          kind: AttentionKind.fatigue,
          priority: w.level == FatigueLevel.warning ? 1 : 3,
          child: FatigueWarningCard(
            warning: w,
            onDismiss: () async {
              await FatigueWarningDismissals().dismiss(_now, w.level);
              if (mounted) _update(() => _fatigue = null);
            },
          ),
        ),
      if (_adjustments.any(
            (p) => p.canApply || p.state == ProposalState.applying,
          ) &&
          open(AttentionKind.adjustments))
        AttentionItem(
          kind: AttentionKind.adjustments,
          priority: 2,
          child: SectionCard(
            icon: Icons.auto_fix_high_outlined,
            title: l10n.todayAdjustmentsTitle,
            child: ListenableBuilder(
              listenable: PlanProposals.instance,
              builder: (context, _) => Column(
                children: [
                  for (final p in _adjustments)
                    if (p.canApply || p.state == ProposalState.applying)
                      ProposalCard(proposal: p),
                ],
              ),
            ),
          ),
        ),
      if (_raceDays case final days?
          when !_raceWeek && open(AttentionKind.race))
        AttentionItem(
          kind: AttentionKind.race,
          priority: 4,
          child: Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 48, 14),
              child: Row(
                children: [
                  Icon(Icons.flag_outlined, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.todayRaceCountdown(days),
                      key: const ValueKey('race-countdown'),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      if (_dueGear.isNotEmpty && open(AttentionKind.gear))
        AttentionItem(
          kind: AttentionKind.gear,
          priority: 5,
          child: Card(
            key: const ValueKey('gear-due'),
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 48, 8),
              child: Row(
                children: [
                  Icon(Icons.build_outlined, color: scheme.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.gearAttention(
                        '${_dueGear.first.gear.name} · '
                        '${_dueGear.first.reminder.name}',
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const GearScreen()),
                    ),
                    child: Text(l10n.gearReview),
                  ),
                ],
              ),
            ),
          ),
        ),
      if (open(AttentionKind.thresholds) && _thresholds > 0)
        AttentionItem(
          kind: AttentionKind.thresholds,
          priority: 6,
          child: _thresholdSection(),
        ),
    ];
  }

  void _toggleFold(TodaySection section) =>
      _layout.setCollapsed(section, !_layout.isCollapsed(section));

  /// FTP and threshold pace say more on the athlete row than "synced with
  /// Intervals.icu" does; fall back to that when nothing is loaded yet.
  String _describeAthlete(AppLocalizations l10n) {
    final parts = <String>[];
    for (final sport in const ['Ride', 'Run']) {
      final settings = _session.settingsForSport(sport);
      final ftp = settings?.ftp;
      if (ftp != null && ftp > 0) parts.add('$sport ${l10n.ftpValue(ftp)}');
    }
    return parts.isEmpty ? l10n.syncedWithIntervals : parts.join(' · ');
  }
}
