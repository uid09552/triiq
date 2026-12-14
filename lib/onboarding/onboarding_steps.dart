part of 'onboarding_screen.dart';

/// The content of each onboarding step.
extension _OnboardingSteps on _OnboardingScreenState {
  Widget _title(BuildContext context, IconData icon, String text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 40, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 12),
      Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 12),
    ],
  );

  Widget _actions({
    required String primary,
    required VoidCallback? onPrimary,
    VoidCallback? onSkip,
    Key? primaryKey,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: OverflowBar(
        alignment: onSkip == null
            ? MainAxisAlignment.end
            : MainAxisAlignment.spaceBetween,
        overflowAlignment: OverflowBarAlignment.end,
        overflowSpacing: 8,
        children: [
          if (onSkip != null)
            TextButton(
              key: const ValueKey('onboarding-skip-step'),
              onPressed: onSkip,
              child: Text(l10n.obSkipStep),
            ),
          FilledButton(
            key: primaryKey ?? const ValueKey('onboarding-next'),
            onPressed: onPrimary,
            child: Text(primary),
          ),
        ],
      ),
    );
  }

  List<Widget> _welcome(BuildContext context, AppLocalizations l10n) => [
    if (widget.guided) ...[
      _title(context, Icons.assistant_navigation, l10n.obGuidedTitle),
      Text(l10n.obGuidedBody),
    ] else ...[
      _title(context, Icons.waving_hand_outlined, l10n.obWelcomeTitle),
      Text(l10n.obWelcomeBody),
    ],
    const SizedBox(height: 16),
    Card(
      child: ListTile(
        leading: const Icon(Icons.privacy_tip_outlined),
        title: Text(l10n.obWelcomePrivacy),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const PrivacyScreen())),
      ),
    ),
    _actions(primary: l10n.obGetStarted, onPrimary: _next),
  ];

  List<Widget> _connectStep(BuildContext context, AppLocalizations l10n) {
    final busy = _sync == _Sync.connecting || _sync == _Sync.syncing;
    final connected =
        _sync == _Sync.synced ||
        _sync == _Sync.failed ||
        _sync == _Sync.syncing;
    final name =
        (widget.athleteName ?? () => IntervalsSession.instance.athleteName)();
    return [
      _title(context, Icons.link, l10n.obConnectTitle),
      Text(l10n.obConnectBody),
      const SizedBox(height: 16),
      if (!connected)
        IntervalsLoginButton(
          available: widget.loginAvailable,
          login: widget.login,
          onBusyChanged: (busy) => _update(
            () => _sync = busy
                ? _Sync.connecting
                : (_sync == _Sync.connecting ? _Sync.idle : _sync),
          ),
          onError: (message) => _update(() => _connectError = message),
          onConnected: () {
            _update(() => _connectError = null);
            _syncAfterConnect();
          },
        ),
      TextField(
        key: const ValueKey('onboarding-api-key'),
        controller: _apiKey,
        enabled: !busy && !connected,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          labelText: l10n.intervalsApiKeyLabel,
          errorText: _connectError,
          errorMaxLines: 4,
        ),
        onSubmitted: (_) => _connect(),
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(Icons.help_outline, size: 18),
          label: Text(l10n.obWhereKey),
          onPressed: () => launchUrl(
            Uri.parse('https://intervals.icu/settings'),
            mode: LaunchMode.externalApplication,
          ),
        ),
      ),
      if (!connected)
        FilledButton.tonal(
          key: const ValueKey('onboarding-connect'),
          onPressed: busy ? null : _connect,
          child: Text(l10n.obConnect),
        ),
      if (busy || connected) ...[
        const SizedBox(height: 16),
        if (connected)
          Text(
            l10n.obConnected(name ?? '—'),
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        const SizedBox(height: 8),
        if (busy) ...[
          const LinearProgressIndicator(key: ValueKey('onboarding-progress')),
          const SizedBox(height: 8),
          if (_sync == _Sync.syncing) Text(l10n.obSyncing),
        ],
        if (_sync == _Sync.synced && !_wasConnected)
          Text(
            l10n.obSynced(_synced),
            key: const ValueKey('onboarding-synced'),
          ),
        if (_sync == _Sync.failed) Text(l10n.obSyncFailed),
      ],
      _actions(
        primary: l10n.obNext,
        onPrimary: _sync == _Sync.synced || _sync == _Sync.failed
            ? _next
            : null,
        onSkip: busy ? null : _next,
      ),
    ];
  }

  List<Widget> _syncStep(BuildContext context, AppLocalizations l10n) {
    final connected = _connected;
    final busy = _data == _Data.syncing;
    final result = _dataResult;
    return [
      _title(context, Icons.sync, l10n.obSyncTitle),
      Text(l10n.obSyncBody),
      const SizedBox(height: 16),
      if (!connected)
        Text(
          l10n.obNeedsConnection,
          key: const ValueKey('onboarding-sync-offline'),
        )
      else ...[
        SegmentedButton<SyncScope>(
          key: const ValueKey('onboarding-sync-scope'),
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: SyncScope.month,
              label: Text(l10n.obSyncMonth),
            ),
            ButtonSegment(value: SyncScope.year, label: Text(l10n.obSyncYear)),
            ButtonSegment(value: SyncScope.all, label: Text(l10n.obSyncAll)),
          ],
          selected: {_scope},
          onSelectionChanged: busy
              ? null
              : (s) => _update(() => _scope = s.first),
        ),
        const SizedBox(height: 8),
        Text(l10n.obSyncHint, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 12),
        FilledButton.tonalIcon(
          key: const ValueKey('onboarding-sync-now'),
          onPressed: busy ? null : _syncData,
          icon: const Icon(Icons.download),
          label: Text(l10n.obSyncNow),
        ),
        if (busy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
          const SyncProgressLine(),
        ],
        if (result != null) ...[
          const SizedBox(height: 12),
          Text(
            l10n.obSyncDone(
              result.activitiesCount,
              result.wellnessCount,
              result.eventsCount,
            ),
            key: const ValueKey('onboarding-sync-done'),
          ),
        ],
        if (_data == _Data.failed) ...[
          const SizedBox(height: 12),
          Text(l10n.obSyncDataFailed),
          if (_dataError != null && _dataError!.kind != SyncFailureKind.unknown)
            Text(
              _dataError!.message(l10n),
              key: const ValueKey('onboarding-sync-error'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
        if (_findings.stravaActivities > 0) ...[
          const SizedBox(height: 12),
          Card(
            key: const ValueKey('onboarding-strava-hint'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(l10n.obStravaHint(_findings.stravaActivities)),
            ),
          ),
        ],
        if (_findings.missingThresholds.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
            key: const ValueKey('onboarding-threshold-hint'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.obThresholdHint(_findings.missingThresholds.join(', ')),
              ),
            ),
          ),
        ],
      ],
      _actions(
        primary: l10n.obNext,
        onPrimary: busy ? null : _next,
        onSkip: busy ? null : _next,
      ),
    ];
  }

  List<Widget> _yearGoalsStep(BuildContext context, AppLocalizations l10n) {
    final labels = {
      'swim': l10n.obSwim,
      'ride': l10n.obRide,
      'run': l10n.obRun,
    };
    return [
      _title(context, Icons.flag_outlined, l10n.obGoalsTitle),
      Text(l10n.obGoalsBody),
      const SizedBox(height: 16),
      for (final sport in labels.keys)
        if (_sports.contains(sport))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              key: ValueKey('onboarding-goal-$sport'),
              controller: _goals[sport],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.obGoalKm(labels[sport]!),
                hintText: l10n.noTargetSet,
                suffixText: 'km',
              ),
            ),
          ),
      _actions(primary: l10n.obNext, onPrimary: _saveGoals, onSkip: _next),
    ];
  }

  List<Widget> _eventsStep(BuildContext context, AppLocalizations l10n) {
    final connected = _connected;
    return [
      _title(context, Icons.emoji_events_outlined, l10n.obEventsTitle),
      Text(l10n.obEventsBody),
      const SizedBox(height: 16),
      if (!connected)
        Text(l10n.obNeedsConnection)
      else ...[
        FilledButton.tonalIcon(
          key: const ValueKey('onboarding-add-race'),
          onPressed: () => _addEvent('RACE_A'),
          icon: const Icon(Icons.emoji_events_outlined),
          label: Text(l10n.obAddRace),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('onboarding-add-event'),
          onPressed: () => _addEvent(null),
          icon: const Icon(Icons.event_note_outlined),
          label: Text(l10n.obAddEvent),
        ),
        if (_eventsAdded > 0) ...[
          const SizedBox(height: 12),
          Text(
            l10n.obEventsAdded(_eventsAdded),
            key: const ValueKey('onboarding-events-added'),
          ),
        ],
      ],
      _actions(primary: l10n.obNext, onPrimary: _next, onSkip: _next),
    ];
  }

  List<Widget> _training(BuildContext context, AppLocalizations l10n) {
    final labels = {
      'swim': l10n.obSwim,
      'ride': l10n.obRide,
      'run': l10n.obRun,
    };
    final icons = {
      'swim': Icons.pool,
      'ride': Icons.directions_bike,
      'run': Icons.directions_run,
    };
    return [
      _title(context, Icons.fitness_center, l10n.obTrainingTitle),
      Text(l10n.obTrainingBody),
      const SizedBox(height: 16),
      Wrap(
        spacing: 8,
        children: [
          for (final sport in labels.keys)
            FilterChip(
              key: ValueKey('onboarding-sport-$sport'),
              avatar: Icon(icons[sport], size: 18),
              label: Text(labels[sport]!),
              selected: _sports.contains(sport),
              onSelected: (on) => _update(
                () => on ? _sports.add(sport) : _sports.remove(sport),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      for (final sport in labels.keys)
        if (_sports.contains(sport))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              key: ValueKey('onboarding-hours-$sport'),
              controller: _hours[sport],
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.obHoursPerWeek(labels[sport]!),
              ),
            ),
          ),
      _actions(primary: l10n.obNext, onPrimary: _saveTraining, onSkip: _next),
    ];
  }

  List<Widget> _ai(BuildContext context, AppLocalizations l10n) => [
    _title(context, Icons.auto_awesome_outlined, l10n.obAiTitle),
    Text(l10n.obAiBody),
    if (widget.guided && _llm.isConfigured) ...[
      const SizedBox(height: 8),
      Text(
        l10n.obAiConfigured,
        key: const ValueKey('onboarding-ai-configured'),
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
    ],
    const SizedBox(height: 16),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          key: const ValueKey('onboarding-ai-none'),
          label: Text(l10n.obAiNone),
          selected: _provider == null,
          onSelected: (_) => _update(() => _provider = null),
        ),
        ChoiceChip(
          key: const ValueKey('onboarding-ai-claude'),
          label: Text(l10n.claudeLabel),
          selected: _provider == LlmProvider.claude,
          onSelected: (_) => _update(() => _provider = LlmProvider.claude),
        ),
        ChoiceChip(
          key: const ValueKey('onboarding-ai-ollama'),
          label: Text(l10n.ollamaLabel),
          selected: _provider == LlmProvider.ollama,
          onSelected: (_) => _update(() => _provider = LlmProvider.ollama),
        ),
        ChoiceChip(
          key: const ValueKey('onboarding-ai-openai'),
          label: Text(l10n.openaiLabel),
          selected: _provider == LlmProvider.openai,
          onSelected: (_) => _update(() => _provider = LlmProvider.openai),
        ),
      ],
    ),
    const SizedBox(height: 16),
    if (_provider == LlmProvider.ollama) ...[
      TextField(
        key: const ValueKey('onboarding-ollama-url'),
        controller: _ollamaUrl,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(labelText: l10n.obOllamaServer),
      ),
      const SizedBox(height: 12),
    ],
    if (_provider == LlmProvider.openai) ...[
      TextField(
        key: const ValueKey('onboarding-openai-url'),
        controller: _openAiUrl,
        keyboardType: TextInputType.url,
        autocorrect: false,
        onChanged: (_) => _update(() {}),
        decoration: InputDecoration(
          labelText: l10n.openaiBaseUrlLabel,
          errorText: checkOpenAiBaseUrl(_openAiUrl.text) == null
              ? null
              : openAiUrlProblemText(
                  l10n,
                  checkOpenAiBaseUrl(_openAiUrl.text)!,
                  _openAiUrl.text,
                ),
          errorMaxLines: 3,
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const ValueKey('onboarding-openai-model'),
        controller: _openAiModel,
        autocorrect: false,
        decoration: InputDecoration(labelText: l10n.openaiModelLabel),
      ),
      const SizedBox(height: 12),
    ],
    if (_provider != null)
      TextField(
        key: const ValueKey('onboarding-ai-key'),
        controller: _aiKey,
        onChanged: (_) => _update(() {}),
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(
          labelText: switch (_provider) {
            LlmProvider.claude => l10n.claudeApiKeyLabel,
            LlmProvider.openai => l10n.openaiApiKeyOptionalLabel,
            _ => l10n.ollamaApiKeyOptionalLabel,
          },
        ),
      ),
    _actions(
      primary: _provider == null || _keepAi ? l10n.obNext : l10n.obAiSave,
      onPrimary:
          _savingAi ||
              (_provider == LlmProvider.claude &&
                  _aiKey.text.trim().isEmpty &&
                  !_keepAi) ||
              (_provider == LlmProvider.openai &&
                  !isValidOpenAiBaseUrl(_openAiUrl.text))
          ? null
          : _saveAi,
      onSkip: _next,
    ),
  ];

  List<Widget> _done(BuildContext context, AppLocalizations l10n) => [
    _title(context, Icons.check_circle_outline, l10n.obDoneTitle),
    Text(widget.guided ? l10n.obGuidedDoneBody : l10n.obDoneBody),
    _actions(
      primary: widget.guided ? l10n.obBackToSettings : l10n.obOpenToday,
      onPrimary: _finish,
      primaryKey: const ValueKey('onboarding-finish'),
    ),
  ];
}
