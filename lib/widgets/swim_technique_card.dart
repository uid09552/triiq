import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../plan/knowledge.dart';
import '../plan/swim_technique.dart';

String equipmentLabel(AppLocalizations l10n, String id) => switch (id) {
  'snorkel' => l10n.equipmentSnorkel,
  'fins' => l10n.equipmentFins,
  'paddles' => l10n.equipmentPaddles,
  'pull buoy' => l10n.equipmentPullBuoy,
  'ankle band' => l10n.equipmentAnkleBand,
  'tempo trainer' => l10n.equipmentTempoTrainer,
  _ => id,
};

/// A technique set explained in the app's language: purpose, when to swim
/// it, the shoulder warning, and each drill to unfold. Draws nothing for an
/// unknown [setId].
class SwimTechniqueCard extends StatefulWidget {
  const SwimTechniqueCard({super.key, required this.setId, this.knowledge});

  final String setId;

  /// Test seam; the app reads the bundled spec.
  final KnowledgeRepository? knowledge;

  @override
  State<SwimTechniqueCard> createState() => _SwimTechniqueCardState();
}

class _SwimTechniqueCardState extends State<SwimTechniqueCard> {
  late final Future<TrainingKnowledge> _knowledge =
      (widget.knowledge ?? KnowledgeRepository()).load();

  @override
  Widget build(BuildContext context) => FutureBuilder<TrainingKnowledge>(
    future: _knowledge,
    builder: (context, snapshot) {
      final knowledge = snapshot.data;
      final set = knowledge?.swimSets
          .where((s) => s.id == widget.setId)
          .firstOrNull;
      if (knowledge == null || set == null) return const SizedBox.shrink();
      return _card(context, knowledge, set);
    },
  );

  Widget _card(BuildContext context, TrainingKnowledge knowledge, SwimSet set) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final text = set.text(language);
    Widget field(String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          Text(value, style: theme.textTheme.bodySmall),
        ],
      ),
    );
    return Card(
      key: const ValueKey('swim-technique-card'),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text.name, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(text.purpose, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            field(l10n.techniqueWhen, text.when),
            if (set.load != 'low')
              Text(
                l10n.techniqueShoulder,
                key: const ValueKey('technique-shoulder'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            for (final id in set.drillIds)
              if (knowledge.drills[id] case final drill?)
                ExpansionTile(
                  key: ValueKey('drill-$id'),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: EdgeInsets.zero,
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(
                    drill.text(language).name,
                    style: theme.textTheme.bodyMedium,
                  ),
                  children: [
                    field(l10n.techniqueHow, drill.text(language).how),
                    field(l10n.techniqueCue, drill.text(language).cue),
                    field(l10n.techniqueFault, drill.text(language).fault),
                    if (drill.equipment.isNotEmpty)
                      field(
                        l10n.techniqueEquipment,
                        drill.equipment
                            .map((e) => equipmentLabel(l10n, e))
                            .join(', '),
                      ),
                    field(l10n.techniqueNext, drill.text(language).progression),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}
