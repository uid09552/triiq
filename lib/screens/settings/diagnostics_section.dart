import 'package:material_ui/material_ui.dart';

import '../../diagnostics/diagnostics_report.dart';
import '../../diagnostics/error_log.dart';
import '../../l10n/app_localizations.dart';

/// Settings → "Share diagnostics": exports the local error log plus version,
/// platform, schema and last sync state. Nothing leaves the device unless the
/// athlete picks a target in the share sheet / save dialog.
class DiagnosticsSettingsSection extends StatefulWidget {
  const DiagnosticsSettingsSection({super.key, this.files});

  final DiagnosticsFiles? files;

  @override
  State<DiagnosticsSettingsSection> createState() =>
      _DiagnosticsSettingsSectionState();
}

class _DiagnosticsSettingsSectionState
    extends State<DiagnosticsSettingsSection> {
  late final _files = widget.files ?? DiagnosticsFiles();
  bool _busy = false;

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _share() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    try {
      final path = await _files.export();
      if (!mounted) return;
      _say(path == null ? l10n.diagShared : l10n.diagSaved(path));
    } catch (error, stack) {
      logCaught('diagnostics', error, stack);
      if (mounted) _say(l10n.diagFailed('$error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 24),
        Text(l10n.diagTitle, style: text.titleSmall),
        const SizedBox(height: 4),
        Text(l10n.diagBody, style: text.bodySmall),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('diagnostics-share'),
          onPressed: _busy ? null : _share,
          icon: const Icon(Icons.bug_report_outlined),
          label: Text(l10n.diagShare),
        ),
      ],
    );
  }
}
