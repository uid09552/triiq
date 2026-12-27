part of 'train_now_screen.dart';

/// Creating the proposal: in Intervals.icu, in place of a planned session, or
/// on the calendar.
extension _TrainNowCreate on _TrainNowScreenState {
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
    _update(() => _publishing = true);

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
      _update(() => _publishing = false);
      _showMessage('$error');
      return;
    }

    if (!mounted) return;
    _update(() => _publishing = false);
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
    await _confirmAndCreate(proposed);
  }

  /// Shows [proposed] and, once confirmed, writes it: added, or in place of
  /// the planned session.
  Future<void> _confirmAndCreate(PlannedWorkoutDraft proposed) async {
    final l10n = AppLocalizations.of(context)!;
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

    _update(() => _publishing = true);
    try {
      final event = await _workoutService.createPlannedWorkout(proposed);
      // Pull the new session straight back down so Today and Calendar show
      // it without waiting for the next background sync: the whole month it
      // landed in, which is what Calendar caches by, plus the Today window
      // when that reaches past the month's edge.
      try {
        await _syncService.syncMonth(proposed.date);
        final (windowStart, windowEnd) = SyncService.todayWindow();
        if (!_TrainNowScreenState._isSameMonth(windowStart, proposed.date) ||
            !_TrainNowScreenState._isSameMonth(windowEnd, proposed.date)) {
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
      if (mounted) _update(() => _publishing = false);
    }
  }

  /// Puts [draft] in [reference]'s place via [PlanActions], and says how
  /// that went — with **Undo** whenever the old session is gone and the new
  /// one is known, which puts the old one back exactly.
  Future<void> _replace(LocalEvent reference, PlannedWorkoutDraft draft) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    _update(() => _publishing = true);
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
      if (mounted) _update(() => _publishing = false);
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

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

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
          _TrainNowScreenState._sportLabel(l10n, _sport),
        );
}
