import 'package:material_ui/material_ui.dart';

import '../data/sync/sync_service.dart';
import '../data/sync/sync_support.dart';
import '../l10n/app_localizations.dart';

/// "Synced 2023 of 2018–2026" while a multi-window sync runs; nothing for a
/// short sync (a single window) or when none is running.
class SyncProgressLine extends StatelessWidget {
  const SyncProgressLine({super.key, this.listenable});

  /// Overridable for tests; defaults to the app-wide [SyncService.progress].
  final ValueNotifier<SyncProgress?>? listenable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<SyncProgress?>(
      valueListenable: listenable ?? SyncService.progress,
      builder: (context, p, _) {
        if (p == null || p.total < 2) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            l10n.syncProgress(p.year, p.rangeOldest.year, p.rangeNewest.year),
            key: const ValueKey('sync-progress'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      },
    );
  }
}
