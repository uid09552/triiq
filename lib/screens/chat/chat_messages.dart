part of 'chat_screen.dart';

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.configured,
    required this.onSuggestion,
    this.facts = const StarterFacts(),
    this.needsConsent = false,
  });

  final StarterFacts facts;

  final bool configured;

  /// A provider is set up but the athlete hasn't agreed to data being sent.
  final bool needsConsent;

  /// Tapping a starter question sends it, so a blank screen isn't the first
  /// thing an athlete has to think of a question for.
  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: inkDecoration(context, shape: BoxShape.circle),
              child: const Icon(
                Icons.auto_awesome,
                color: DesignColors.onInk,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              configured ? l10n.askAboutTraining : l10n.obSetupTrainerTitle,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            if (needsConsent) ...[
              const SizedBox(height: 16),
              const AiConsentCard(),
            ] else if (!configured) ...[
              const SizedBox(height: 16),
              Text(
                l10n.obSetupTrainerBody,
                key: const ValueKey('chat-setup-body'),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (i, label) in [
                    l10n.obProviderClaude,
                    l10n.obProviderOpenAI,
                    l10n.obProviderOllama,
                  ].indexed)
                    (i == 0 ? FilledButton.tonal : OutlinedButton.new)(
                      key: ValueKey('chat-setup-provider-$i'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SettingsGroupScreen(
                            group: SettingsGroup.ai,
                          ),
                        ),
                      ),
                      child: Text(label),
                    ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (facts.missedDate case final d?)
                    ActionChip(
                      key: const ValueKey('starter-missed'),
                      label: Text(l10n.starterMissed(_dayName(context, d))),
                      onPressed: () => onSuggestion(
                        l10n.starterMissedText(_dayName(context, d)),
                      ),
                    ),
                  if (facts.formIsLow)
                    ActionChip(
                      key: const ValueKey('starter-form'),
                      label: Text(
                        l10n.starterForm(facts.form!.round().toString()),
                      ),
                      onPressed: () => onSuggestion(
                        l10n.starterFormText(facts.form!.round().toString()),
                      ),
                    ),
                  if (facts.missedDate == null && !facts.formIsLow)
                    for (final suggestion in [
                      l10n.chatSuggestionLastWeek,
                      l10n.chatSuggestionRecovered,
                      l10n.chatSuggestionIntensity,
                    ])
                      ActionChip(
                        label: Text(suggestion),
                        onPressed: () => onSuggestion(suggestion),
                      ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  // Each opens the matching mode: pick the days, see the
                  // changes, apply them (sessions after the window stay).
                  for (final (key, label, mode) in [
                    ('sick', l10n.chipSick, LifeMode.unwell),
                    ('travel', l10n.chipTravel, LifeMode.travel),
                    ('short', l10n.chipShortOnTime, LifeMode.timeCrunched),
                  ])
                    ActionChip(
                      key: ValueKey('chip-$key'),
                      avatar: const Icon(Icons.bolt, size: 16),
                      label: Text(label),
                      onPressed: () =>
                          showLifeModeSheet(context, initial: mode),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The "what the agent is doing right now" line under the transcript.
class _ActivityLine extends StatelessWidget {
  const _ActivityLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final TranscriptMessage message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fromUser = message.fromUser;

    final avatar = Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: message.isError
            ? colorScheme.errorContainer
            : fromUser
            ? colorScheme.surfaceContainerHighest
            : inkDecoration(context).color,
      ),
      child: Icon(
        message.isError
            ? Icons.error_outline
            : fromUser
            ? Icons.person
            : Icons.auto_awesome,
        size: 16,
        color: message.isError
            ? colorScheme.onErrorContainer
            : fromUser
            ? colorScheme.onSurfaceVariant
            : DesignColors.onInk,
      ),
    );

    final bubble = Flexible(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: message.isError
              ? colorScheme.errorContainer
              : fromUser
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(12),
            topRight: const Radius.circular(12),
            bottomLeft: Radius.circular(fromUser ? 16 : 4),
            bottomRight: Radius.circular(fromUser ? 4 : 16),
          ),
        ),
        child: !fromUser && !message.isError
            ? _ReplyContent(message: message)
            : SelectableText(
                message.text,
                style: message.isError
                    ? TextStyle(color: colorScheme.onErrorContainer)
                    : null,
              ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: fromUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: fromUser
            ? [bubble, const SizedBox(width: 8), avatar]
            : [avatar, const SizedBox(width: 8), bubble],
      ),
    );
  }
}

/// A message bubble with, for a reply, the proposals it made underneath.
class _MessageWithProposals extends StatelessWidget {
  const _MessageWithProposals({required this.message});

  final TranscriptMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.redFlags.isNotEmpty) {
      return _RedFlagCard(flags: message.redFlags);
    }
    if (message.proposals.isEmpty && message.navigations.isEmpty) {
      return _ChatBubble(message: message);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChatBubble(message: message),
        for (final p in message.proposals) ProposalCard(proposal: p),
        for (final id in message.navigations) NavigationCard(destinationId: id),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// A reply's body: the switch notes (if the first model failed), the
/// markdown, and the chip naming the model that answered.
class _ReplyContent extends StatelessWidget {
  const _ReplyContent({required this.message});

  final TranscriptMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontStyle: FontStyle.italic,
    );
    final answeredBy = message.answeredBy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final note in message.switchNotes)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              key: const ValueKey('chat-model-switched'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.swap_horiz,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(note, style: muted)),
              ],
            ),
          ),
        if (message.text.isNotEmpty || message.switchNotes.isEmpty)
          MarkdownReply(text: message.text),
        if (message.dietConcerns.isNotEmpty) const _DietNote(),
        if (message.text.isNotEmpty) _ReplyMeta(message: message),
        if (answeredBy != null && message.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Semantics(
              container: true,
              label: l10n.chatAnsweredBy(answeredBy),
              excludeSemantics: true,
              child: Container(
                key: const ValueKey('chat-answered-by'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_outlined,
                      size: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        answeredBy,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The data tools whose results an answer is built from, as plain nouns.
/// Tools that only act (propose, open a page, sync, remember) are not
/// sources.
String? toolSourceLabel(AppLocalizations l10n, String tool) => switch (tool) {
  'get_athlete_context' => l10n.chatSrcAthlete,
  'get_daily_metrics' => l10n.chatSrcMetrics,
  'get_activities' => l10n.chatSrcActivities,
  'get_planned_workouts' => l10n.chatSrcPlanned,
  'get_training_summary' => l10n.chatSrcSummary,
  'get_training_guidance' => l10n.chatSrcGuidance,
  'get_training_plan' => l10n.chatSrcPlan,
  'get_readiness' => l10n.chatSrcReadiness,
  'get_fatigue_warning' => l10n.chatSrcFatigue,
  'get_fitness_forecast' => l10n.chatSrcForecast,
  'get_health_status' => l10n.chatSrcHealth,
  'get_performance_curve' => l10n.chatSrcCurves,
  'get_plan_adjustments' => l10n.chatSrcAdjust,
  'get_race_prediction' => l10n.chatSrcRace,
  'get_threshold_suggestions' => l10n.chatSrcThresholds,
  'get_weekly_review' => l10n.chatSrcWeekly,
  'get_bricks' => l10n.chatSrcBricks,
  'get_session_template' => l10n.chatSrcTemplate,
  'get_swim_technique' => l10n.chatSrcSwimTechnique,
  _ => null,
};

/// Under a reply: what it is based on (one tap shows the sources and how
/// fresh the data was), what it used in tokens and, with a price, about
/// what it cost; and a note when the athlete stopped it.
class _ReplyMeta extends StatefulWidget {
  const _ReplyMeta({required this.message});

  final TranscriptMessage message;

  @override
  State<_ReplyMeta> createState() => _ReplyMetaState();
}

class _ReplyMetaState extends State<_ReplyMeta> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final m = widget.message;
    final muted = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final sources = <String>[
      for (final t in m.toolsUsed) ?toolSourceLabel(l10n, t),
    ];
    final usage = m.usage;
    String? usageLine;
    if (usage != null) {
      final tokens = formatTokens(usage.totalTokens);
      final cost = UsageLedger.instance.prices.costOf(usage);
      usageLine = usage.local
          ? l10n.chatUsageLocal(tokens)
          : cost == null
          ? l10n.chatUsageNoPrice(tokens)
          : l10n.chatUsageCost(tokens, formatCost(cost));
    }
    final asOf = m.dataAsOf;
    final when = asOf == null
        ? null
        : DateFormat.MMMd(locale).add_Hm().format(asOf);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const ValueKey('chat-based-on'),
            borderRadius: BorderRadius.circular(6),
            onTap: sources.isEmpty
                ? null
                : () => setState(() => _open = !_open),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    sources.isEmpty
                        ? l10n.chatBasedOnNothing
                        : l10n.chatBasedOn(sources.join(', ')),
                    maxLines: _open ? null : 1,
                    overflow: _open ? null : TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                if (sources.isNotEmpty)
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
              ],
            ),
          ),
          if (_open && when != null)
            Text(
              l10n.chatDataAsOf(when),
              key: const ValueKey('chat-data-as-of'),
              style: muted,
            ),
          if (usageLine != null)
            Text(usageLine, key: const ValueKey('chat-usage'), style: muted),
          if (m.stopped)
            Text(
              l10n.chatStopped,
              key: const ValueKey('chat-stopped'),
              style: muted,
            ),
        ],
      ),
    );
  }
}

/// Shown at once under a message whose words suggest something that needs a
/// doctor rather than a training tip. It does not replace the trainer's
/// reply and does not judge: it says what to do and that TriIQ cannot.
class _RedFlagCard extends StatelessWidget {
  const _RedFlagCard({required this.flags});

  final List<RedFlag> flags;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    String label(RedFlag f) => switch (f) {
      RedFlag.chestPain => l10n.redFlagChestPain,
      RedFlag.fainting => l10n.redFlagFainting,
      RedFlag.breathing => l10n.redFlagBreathing,
      RedFlag.palpitations => l10n.redFlagPalpitations,
      RedFlag.disorderedEating => l10n.redFlagEating,
      RedFlag.pregnancy => l10n.redFlagPregnancy,
      RedFlag.severePain => l10n.redFlagSeverePain,
    };
    return Card(
      key: const ValueKey('red-flag-card'),
      color: scheme.errorContainer,
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.health_and_safety_outlined,
              color: scheme.onErrorContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.redFlagTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onErrorContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.redFlagBody(flags.map(label).join(', ')),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _dayName(BuildContext context, DateTime d) =>
    DateFormat.EEEE(Localizations.localeOf(context).toString()).format(d);

/// Under a reply that set a calorie or weight target, a deficit or
/// fasting: TriIQ does not give diet targets, whatever the model wrote.
class _DietNote extends StatelessWidget {
  const _DietNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      key: const ValueKey('diet-note'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(DesignRadius.panel),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.no_food_outlined,
            size: 20,
            color: theme.colorScheme.onTertiaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.dietNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
