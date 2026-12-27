import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../plan/knowledge.dart';
import '../../plan/swim_technique.dart';
import '../../theme/design_tokens.dart';
import '../../widgets/swim_technique_card.dart';

String swimLevelLabel(AppLocalizations l10n, SwimLevel level) =>
    switch (level) {
      SwimLevel.basic => l10n.swimLevelBasic,
      SwimLevel.advanced => l10n.swimLevelAdvanced,
      SwimLevel.specialist => l10n.swimLevelSpecialist,
    };

/// The technique sets of a level, to read through and take one. Pops the
/// chosen [SwimSet]; works without an AI provider.
class TechniqueSetsScreen extends StatefulWidget {
  const TechniqueSetsScreen({
    super.key,
    required this.minutes,
    this.level = SwimLevel.advanced,
    this.knowledge,
  });

  /// Session length the steps are sized for (at least 30).
  final int minutes;
  final SwimLevel level;

  /// Test seam; the app reads the bundled spec.
  final KnowledgeRepository? knowledge;

  @override
  State<TechniqueSetsScreen> createState() => _TechniqueSetsScreenState();
}

class _TechniqueSetsScreenState extends State<TechniqueSetsScreen> {
  late SwimLevel _level = widget.level == SwimLevel.basic
      ? SwimLevel.advanced
      : widget.level;
  late final _repository = widget.knowledge ?? KnowledgeRepository();
  late final Future<TrainingKnowledge> _knowledge = _repository.load();

  Future<void> _open(TrainingKnowledge knowledge, SwimSet set) async {
    final chosen = await Navigator.of(context).push<SwimSet>(
      MaterialPageRoute(
        builder: (_) => _SetDetail(
          set: set,
          knowledge: knowledge,
          repository: _repository,
          minutes: widget.minutes,
        ),
      ),
    );
    if (chosen != null && mounted) Navigator.of(context).pop(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.techniqueSets)),
      body: FutureBuilder<TrainingKnowledge>(
        future: _knowledge,
        builder: (context, snapshot) {
          final knowledge = snapshot.data;
          if (knowledge == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<SwimLevel>(
                key: const ValueKey('technique-level'),
                showSelectedIcon: false,
                segments: [
                  for (final level in const [
                    SwimLevel.advanced,
                    SwimLevel.specialist,
                  ])
                    ButtonSegment(
                      value: level,
                      label: Text(swimLevelLabel(l10n, level)),
                    ),
                ],
                selected: {_level},
                onSelectionChanged: (s) => setState(() => _level = s.first),
              ),
              const SizedBox(height: 8),
              Text(
                _level == SwimLevel.advanced
                    ? l10n.swimLevelAdvancedHelp
                    : l10n.swimLevelSpecialistHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final set in swimSetsFor(knowledge.swimSets, _level))
                Card(
                  child: ListTile(
                    key: ValueKey('technique-set-${set.id}'),
                    title: Text(set.text(language).name),
                    subtitle: Text(set.text(language).purpose),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _open(knowledge, set),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SetDetail extends StatelessWidget {
  const _SetDetail({
    required this.set,
    required this.knowledge,
    required this.repository,
    required this.minutes,
  });

  final SwimSet set;
  final TrainingKnowledge knowledge;
  final KnowledgeRepository repository;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final rendered = renderSwimSet(set, knowledge.drills, minutes);
    return Scaffold(
      appBar: AppBar(title: Text(set.text(language).name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwimTechniqueCard(setId: set.id, knowledge: repository),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(DesignRadius.card),
            ),
            child: SelectableText(
              rendered.description,
              key: const ValueKey('technique-steps'),
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: DesignFonts.code,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('technique-use'),
            onPressed: () => Navigator.of(context).pop(set),
            child: Text(l10n.techniqueUseSet),
          ),
        ],
      ),
    );
  }
}
