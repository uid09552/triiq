part of 'today_hero_card.dart';

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.date, required this.locale});

  final DateTime date;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ExcludeSemantics(
      child: Container(
        width: 44,
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              DateFormat.MMM(locale).format(date).toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
            Text(
              '${date.day}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One of today's sessions still to do. Tap opens its steps; swipe right
/// logs how it felt, swipe left moves it to tomorrow — both also as screen
/// reader actions and in the ⋯ menu.
class _SessionRow extends StatelessWidget {
  const _SessionRow({
    required this.event,
    required this.onOpen,
    required this.onFeel,
    this.onMove,
  });

  final LocalEvent event;
  final VoidCallback onOpen;
  final VoidCallback onFeel;
  final VoidCallback? onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = sportColor(event.type, scheme);
    final details = [
      if (event.type != null) event.type!,
      if (event.indoor) l10n.indoorLabel,
      if ((event.plannedTime ?? 0) > 0) _minutes(event.plannedTime!),
      if (event.plannedLoad != null) '${event.plannedLoad} ${l10n.tssSuffix}',
    ].join(' · ');

    Widget row = InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Row(
          children: [
            // Hold the icon to see the session's details (type, dates, notes);
            // a tap anywhere on the row opens it as before.
            Peekable(
              preview: (_) => EventPeek(event: event),
              child: SizedBox(
                key: ValueKey('hero-icon-${event.id}'),
                width: 40,
                height: 40,
                child: Icon(
                  activityTypeIcon(event.type),
                  color: color,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.name ?? event.type ?? l10n.plannedSessionFallback,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (details.isNotEmpty)
                    Text(
                      details,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );

    Widget bg(Color c, IconData icon, String label, Alignment align) =>
        Container(
          color: c,
          alignment: align,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: DesignColors.onInk, size: 20),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DesignColors.onInk,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        );

    row = Dismissible(
      key: ValueKey('hero-swipe-${event.id}'),
      direction: onMove == null
          ? DismissDirection.startToEnd
          : DismissDirection.horizontal,
      background: bg(
        scheme.primary,
        Icons.mood,
        l10n.heroActionFeel,
        Alignment.centerLeft,
      ),
      secondaryBackground: onMove == null
          ? null
          : bg(
              scheme.secondary,
              Icons.redo,
              l10n.heroMoveToTomorrow,
              Alignment.centerRight,
            ),
      // The row never goes away here: a move re-reads Today (with Undo on
      // the snackbar), the feel dialog leaves it be.
      confirmDismiss: (direction) async {
        HapticFeedback.selectionClick();
        if (direction == DismissDirection.endToStart) {
          onMove?.call();
        } else {
          onFeel();
        }
        return false;
      },
      child: row,
    );

    return Semantics(
      key: ValueKey('hero-session-${event.id}'),
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.heroActionFeel): onFeel,
        CustomSemanticsAction(label: l10n.heroMoveToTomorrow): ?onMove,
      },
      child: row,
    );
  }
}

/// After the session: what was done against what was planned, the
/// performance-trend arrow, and how it felt.
class _ResultView extends StatelessWidget {
  const _ResultView({
    super.key,
    required this.activities,
    required this.planned,
    required this.onOpenActivity,
    this.fatigue,
    this.soreness,
    this.showFeel = true,
  });

  final ValueChanged<LocalActivity> onOpenActivity;
  final List<LocalActivity> activities;
  final List<LocalEvent> planned;
  final int? fatigue;
  final int? soreness;
  final bool showFeel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final matches = matchAll(activities, planned);

    String actual(LocalActivity a) {
      final p = matches[a.id];
      final secs = a.movingTime ?? 0;
      final load = a.trainingLoad;
      final time = p?.plannedTime != null && p!.plannedTime! > 0
          ? l10n.heroResultOf(_minutes(secs), _minutes(p.plannedTime!))
          : (secs > 0 ? _minutes(secs) : null);
      final tss = load == null
          ? null
          : p?.plannedLoad != null
          ? l10n.heroResultOf('$load', '${p!.plannedLoad} ${l10n.tssSuffix}')
          : '$load ${l10n.tssSuffix}';
      return [?time, ?tss].join(' · ');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final a in activities)
          InkWell(
            key: ValueKey('hero-result-${a.id}'),
            onTap: () => onOpenActivity(a),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  // Hold the icon for the session's key figures; a tap on the
                  // row opens the activity.
                  Peekable(
                    preview: (_) => ActivityPeek(activity: a),
                    child: SizedBox(
                      key: ValueKey('hero-result-icon-${a.id}'),
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.check_circle,
                        color: scheme.primary,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.name ?? a.type ?? l10n.activityFallback,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          actual(a),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PerformanceTrendIcon(activity: a, showLabel: true),
                  Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        if (showFeel)
          Text(
            fatigue == null && soreness == null
                ? l10n.heroFeelNotLogged
                : l10n.heroFeelLogged(
                    fatigue?.toString() ?? '–',
                    soreness?.toString() ?? '–',
                  ),
            key: const ValueKey('hero-feel'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _TomorrowStrip extends StatelessWidget {
  const _TomorrowStrip({
    required this.text,
    required this.event,
    required this.onTap,
  });

  final String text;
  final LocalEvent? event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      key: const ValueKey('hero-tomorrow'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            Icon(
              event == null
                  ? Icons.bedtime_outlined
                  : activityTypeIcon(event!.type),
              size: 18,
              color: event == null
                  ? scheme.onSurfaceVariant
                  : sportColor(event!.type, scheme),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
