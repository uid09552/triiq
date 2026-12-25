import 'package:material_ui/material_ui.dart';

import '../../data/gear.dart';
import '../../data/gear_service.dart';
import '../../diagnostics/error_log.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/design_tokens.dart';
import '../../util/clock.dart';

/// The athlete's gear from Intervals.icu with its service reminders.
class GearScreen extends StatefulWidget {
  const GearScreen({super.key, this.service});

  /// Test seam.
  final GearService? service;

  @override
  State<GearScreen> createState() => _GearScreenState();
}

class _GearScreenState extends State<GearScreen> {
  late final GearService _service = widget.service ?? GearService();

  List<Gear>? _gear;
  bool _offline = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cached = await _service.cached();
    if (!mounted) return;
    setState(() => _gear = cached);
    await _refresh();
  }

  Future<void> _refresh() async {
    if (!_service.isConnected) return;
    try {
      final gear = await _service.refresh();
      if (!mounted) return;
      setState(() {
        _gear = gear;
        _offline = false;
      });
    } catch (error, stack) {
      logCaught('gear_screen', error, stack);
      if (mounted) setState(() => _offline = true);
    }
  }

  Future<void> _change(Future<void> Function() change) async {
    setState(() => _busy = true);
    try {
      await change();
      await _refresh();
    } catch (error, stack) {
      logCaught('gear_screen', error, stack);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.gearRefused)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gear = _gear;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.gearTitle)),
      body: gear == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(DesignSpace.s16),
                children: _content(l10n, gear),
              ),
            ),
    );
  }

  List<Widget> _content(AppLocalizations l10n, List<Gear> gear) {
    // Components are listed under the bike they are on.
    final parts = {for (final g in gear) ...g.componentIds};
    final byId = {for (final g in gear) g.id: g};
    final top = [
      for (final g in gear)
        if (!parts.contains(g.id)) g,
    ];
    final active = top.where((g) => !g.retired).toList();
    final retired = top.where((g) => g.retired).toList();
    return [
      if (!_service.isConnected)
        Text(l10n.gearNotConnected)
      else if (_offline)
        Text(l10n.gearOffline),
      if (gear.isEmpty && _service.isConnected && !_offline)
        Text(l10n.gearEmpty),
      for (final g in active) _gearCard(l10n, g, byId),
      if (retired.isNotEmpty)
        ExpansionTile(
          title: Text(l10n.gearRetired),
          children: [for (final g in retired) _gearCard(l10n, g, byId)],
        ),
    ];
  }

  Widget _gearCard(AppLocalizations l10n, Gear gear, Map<String, Gear> byId) {
    final theme = Theme.of(context);
    final distance = gear.distance;
    return Padding(
      padding: const EdgeInsets.only(top: DesignSpace.s12),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(DesignSpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                gear.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (distance != null)
                Text(
                  l10n.gearKm((distance / 1000).round()),
                  style: theme.textTheme.bodySmall,
                ),
              for (final r in gear.reminders) _reminder(l10n, gear, r),
              for (final id in gear.componentIds)
                if (byId[id] case final part? when !part.retired)
                  for (final r in part.reminders)
                    _reminder(l10n, part, r, of: part.name),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reminder(
    AppLocalizations l10n,
    Gear gear,
    GearReminder reminder, {
    String? of,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = scheme.brightness == Brightness.dark;
    final status = reminder.statusAt(clockNow());
    // Icon and word as well as colour.
    final (icon, label, color) = switch (status) {
      ReminderStatus.due => (
        Icons.warning_amber_rounded,
        l10n.gearDue,
        scheme.error,
      ),
      ReminderStatus.soon => (
        Icons.schedule,
        l10n.gearSoon,
        DesignData.power(dark),
      ),
      ReminderStatus.ok => (Icons.check, l10n.gearOk, DesignData.speed(dark)),
    };
    final used = reminder.used.round();
    final limit = reminder.limit.round();
    final usage = switch (reminder.unit) {
      ReminderUnit.distance => l10n.gearUsedDistance(used, limit),
      ReminderUnit.hours => l10n.gearUsedHours(used, limit),
      ReminderUnit.activities => l10n.gearUsedActivities(used, limit),
      ReminderUnit.days => l10n.gearUsedDays(used, limit),
      null => null,
    };
    final name = [?of, reminder.name].join(' · ');
    return Padding(
      key: ValueKey('reminder-${reminder.id}'),
      padding: const EdgeInsets.only(top: DesignSpace.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(name)),
              Icon(icon, size: 16, color: color),
              const SizedBox(width: DesignSpace.s4),
              Text(label, style: theme.textTheme.labelMedium),
            ],
          ),
          if (usage != null) ...[
            const SizedBox(height: DesignSpace.s4),
            LinearProgressIndicator(
              value: reminder.ratio.clamp(0, 1),
              color: color,
              minHeight: 4,
              borderRadius: BorderRadius.circular(DesignRadius.hairline),
            ),
            Text(usage, style: theme.textTheme.bodySmall),
          ],
          if (status != ReminderStatus.ok)
            Wrap(
              spacing: DesignSpace.s8,
              children: [
                TextButton(
                  onPressed: _busy || !_service.isConnected
                      ? null
                      : () => _change(() => _service.markDone(gear, reminder)),
                  child: Text(l10n.gearMarkDone),
                ),
                TextButton(
                  onPressed: _busy || !_service.isConnected
                      ? null
                      : () => _change(() => _service.snooze(gear, reminder)),
                  child: Text(l10n.gearSnooze),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
