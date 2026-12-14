part of 'train_now_screen.dart';

/// What is about to be written to Intervals.icu, shown before it is.
///
/// Creating a calendar entry in someone's training log is not undoable from
/// here, and the step syntax is the agent's work rather than the athlete's,
/// so the whole thing — name, targets and every line of the workout — is on
/// screen before the Create button is.
class _WorkoutPreviewSheet extends StatefulWidget {
  const _WorkoutPreviewSheet({
    required this.draft,
    this.replacing,
    this.canAdd = true,
  });

  final PlannedWorkoutDraft draft;

  /// Today's session the proposal is an alternative to; offers Replace /
  /// Add alongside when set.
  final LocalEvent? replacing;

  /// Whether adding a new workout (in Intervals.icu) is possible at all.
  final bool canAdd;

  @override
  State<_WorkoutPreviewSheet> createState() => _WorkoutPreviewSheetState();
}

class _WorkoutPreviewSheetState extends State<_WorkoutPreviewSheet> {
  late _CreateMode _mode = widget.replacing != null
      ? _CreateMode.replace
      : _CreateMode.add;

  PlannedWorkoutDraft get draft => widget.draft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final replacing = widget.replacing;

    final facts = <String>[
      draft.sport,
      if (draft.indoor) l10n.indoorLabel,
      if (draft.durationSeconds != null)
        '${(draft.durationSeconds! / 60).round()} min',
      if (draft.load != null) '${draft.load} ${l10n.tssSuffix}',
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.createInIntervals,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              draft.name,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              facts.join(' · '),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: WorkoutDescription(text: draft.description),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.workoutParsedByIntervals,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (replacing != null) ...[
              const SizedBox(height: 16),
              SegmentedButton<_CreateMode>(
                key: const ValueKey('create-mode'),
                segments: [
                  ButtonSegment(
                    value: _CreateMode.replace,
                    icon: const Icon(Icons.swap_horiz),
                    label: Text(l10n.replaceTodaySession),
                  ),
                  ButtonSegment(
                    value: _CreateMode.add,
                    enabled: widget.canAdd,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addAlongside),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              if (_mode == _CreateMode.replace) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.replacesSession(
                    replacing.name ?? l10n.plannedSessionFallback,
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelButton),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _mode == _CreateMode.add && !widget.canAdd
                      ? null
                      : () => Navigator.of(context).pop(_mode),
                  icon: const Icon(Icons.add_task_outlined),
                  label: Text(l10n.createButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
