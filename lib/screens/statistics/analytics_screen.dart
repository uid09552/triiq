import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../data/repositories/activities_repository.dart';
import '../../data/repositories/wellness_repository.dart';
import '../../evaluation/training_analytics.dart';
import '../../l10n/app_localizations.dart';
import '../../util/dates.dart';
import '../../widgets/chart_options.dart';
import '../../widgets/charts/line_chart.dart';
import '../../widgets/charts/stacked_bar_chart.dart';
import '../../widgets/section_card.dart';
import '../../widgets/skeleton.dart';
import '../../theme/design_tokens.dart';
import '../../util/clock.dart';

part 'analytics_cards.dart';

/// Training analytics read from the local cache: fitness and load split per
/// sport, intensity distribution, load-safety ratios and the aerobic base.
/// All maths lives in `lib/evaluation/training_analytics.dart`; this screen
/// only loads the cache and draws it.
class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

enum _SafetyMetric { acwr, ramp, monotony }

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  /// Sports switched off in the fitness chart's legend.
  final Set<String> _hiddenFitness = {};
  static const _rangeOptions = [90, 180, 365];

  /// History before the window so CTL, ACWR and monotony are warmed up.
  static const _warmUpDays = 180;

  final _activitiesRepository = ActivitiesRepository();
  final _wellnessRepository = WellnessRepository();

  int _days = 90;
  bool _loading = true;
  bool _atl = false;
  bool _monthly = false;
  _SafetyMetric _metric = _SafetyMetric.acwr;
  LoadSport _aerobicSport = LoadSport.ride;
  int _selectedLoadBucket = -1;
  int _selectedIntensityBucket = -1;

  List<SportFitnessDay> _fitness = const [];
  List<DateTime> _weekStarts = const [];
  List<Map<LoadSport, double>> _weekLoads = const [];
  List<IntensityBucket> _intensity = const [];
  IntensityBucket _intensityTotal = IntensityBucket(
    start: DateTime(2000),
    low: 0,
    moderate: 0,
    high: 0,
    sessionsWithoutZones: 0,
  );
  List<LoadSafetyDay> _safety = const [];
  List<AerobicSession> _aerobic = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final today = dateOnly(clockNow());
    final from = today.subtract(Duration(days: _days - 1));
    final warmFrom = from.subtract(const Duration(days: _warmUpDays));

    final activities = await _activitiesRepository.getRange(
      isoDate(warmFrom),
      isoDate(today),
    );
    final wellness = await _wellnessRepository.getRange(
      isoDate(from.subtract(const Duration(days: 7))),
      isoDate(today),
    );
    final ctlByDate = {
      for (final w in wellness)
        if (w.ctl != null) w.date: w.ctl!,
    };
    final inRange = activities
        .where((a) => a.date.compareTo(isoDate(from)) >= 0)
        .toList();

    final weekStarts = bucketStarts(from, today);
    final buckets = intensityBuckets(
      inRange,
      from: from,
      to: today,
      monthly: _monthly,
    );

    if (!mounted) return;
    setState(() {
      _fitness = sportFitness(activities, from: from, to: today);
      _weekStarts = weekStarts;
      _weekLoads = loadBySportPerBucket(inRange, weekStarts, today);
      _intensity = buckets;
      _intensityTotal = IntensityBucket(
        start: from,
        low: buckets.fold(0, (s, b) => s + b.low),
        moderate: buckets.fold(0, (s, b) => s + b.moderate),
        high: buckets.fold(0, (s, b) => s + b.high),
        sessionsWithoutZones: buckets.fold(
          0,
          (s, b) => s + b.sessionsWithoutZones,
        ),
      );
      _safety = loadSafety(
        activities,
        from: from,
        to: today,
        ctlByDate: ctlByDate,
      );
      _aerobic = aerobicSessions(inRange);
      _selectedLoadBucket = -1;
      _selectedIntensityBucket = -1;
      _loading = false;
    });
  }

  /// One group of options in a sheet — used by every card here so its
  /// selector stays out of the chart's way until asked for.
  void _openOptions(
    String title,
    String label,
    Widget Function(void Function(VoidCallback) apply) control,
  ) {
    showChartOptions(
      context,
      title: title,
      ownerSetState: setState,
      builder: (sheet, apply) =>
          OptionGroup(label: label, child: control(apply)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.anTitle),
        actions: [
          ChartOptionsButton(
            summary: _days == 365
                ? l10n.rangeOneYear
                : l10n.rangeDaysShort(_days),
            onPressed: () => _openOptions(
              l10n.anTitle,
              l10n.chartOptionsRange,
              (apply) => SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final d in _rangeOptions)
                    ButtonSegment(
                      value: d,
                      label: Text(
                        d == 365 ? l10n.rangeOneYear : l10n.rangeDaysShort(d),
                      ),
                    ),
                ],
                selected: {_days},
                onSelectionChanged: (sel) {
                  apply(() => _days = sel.first);
                  _load();
                },
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_loading)
            const Column(
              children: [
                SkeletonCard(height: 190),
                SizedBox(height: 16),
                SkeletonCard(height: 150),
                SizedBox(height: 16),
                SkeletonCard(height: 150),
              ],
            )
          else ...[
            _fitnessCard(context, l10n),
            const SizedBox(height: 16),
            _loadSourceCard(context, l10n),
            const SizedBox(height: 16),
            _intensityCard(context, l10n),
            const SizedBox(height: 16),
            _safetyCard(context, l10n),
            const SizedBox(height: 16),
            _aerobicCard(context, l10n),
          ],
        ],
      ),
    );
  }

  // --- helpers -------------------------------------------------------------

  Color _sportColor(LoadSport s) {
    final scheme = Theme.of(context).colorScheme;
    return switch (s) {
      LoadSport.swim => scheme.primary,
      LoadSport.ride => scheme.tertiary,
      LoadSport.run => scheme.secondary,
      LoadSport.other => scheme.outline,
    };
  }

  String _sportName(AppLocalizations l10n, LoadSport s) => switch (s) {
    LoadSport.swim => l10n.anSportSwim,
    LoadSport.ride => l10n.anSportRide,
    LoadSport.run => l10n.anSportRun,
    LoadSport.other => l10n.anSportOther,
  };

  Color _riskColor(RiskLevel? r) {
    final scheme = Theme.of(context).colorScheme;
    return switch (r) {
      RiskLevel.safe => DesignData.safe,
      RiskLevel.risky => DesignData.risky,
      RiskLevel.high => scheme.error,
      null => scheme.onSurfaceVariant,
    };
  }

  String _riskLabel(
    AppLocalizations l10n,
    RiskLevel r, {
    bool uniform = false,
  }) => switch (r) {
    RiskLevel.safe => l10n.anRiskSafe,
    RiskLevel.risky => l10n.anRiskRisky,
    RiskLevel.high => uniform ? l10n.anRiskHighMonotony : l10n.anRiskHigh,
  };

  Widget _empty(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );

  Widget _hint(String text) => Text(
    text,
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

  // --- 1. fitness by sport -------------------------------------------------

  void _openFitnessOptions(AppLocalizations l10n) => _openOptions(
    l10n.anSportFitnessTitle,
    l10n.chartOptionsView,
    (apply) => SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, label: Text(l10n.ctlLabel)),
        ButtonSegment(value: true, label: Text(l10n.atlLabel)),
      ],
      selected: {_atl},
      onSelectionChanged: (sel) => apply(() => _atl = sel.first),
    ),
  );

  Widget _fitnessCard(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final sports = [
      for (final s in LoadSport.values)
        if (_fitness.any((d) => (d.ctl[s] ?? 0) > 0)) s,
    ];
    final series = <ChartSeries>[
      for (final s in sports)
        ChartSeries(
          label: _sportName(l10n, s),
          color: _sportColor(s),
          values: [for (final d in _fitness) (_atl ? d.atl[s] : d.ctl[s]) ?? 0],
        ),
      if (sports.length > 1)
        ChartSeries(
          label: l10n.anTotalLabel,
          color: Theme.of(context).colorScheme.onSurface,
          strokeWidth: 1.4,
          opacity: 0.6,
          values: [for (final d in _fitness) _atl ? d.totalAtl : d.totalCtl],
        ),
    ];
    return SectionCard(
      icon: Icons.stacked_line_chart,
      title: l10n.anSportFitnessTitle,
      onLongPress: () => _openFitnessOptions(l10n),
      trailing: ChartOptionsButton(
        summary: _atl ? l10n.atlLabel : l10n.ctlLabel,
        onPressed: () => _openFitnessOptions(l10n),
      ),
      child: sports.isEmpty
          ? _empty(l10n.noDataCachedForRange)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 230,
                  child: MetricLineChart(
                    // Re-key so switching CTL/ATL refits the y-scale.
                    key: ValueKey('fitness-$_atl-$_days'),
                    series: series,
                    hiddenSeries: _hiddenFitness,
                    overview: true,
                    labels: [
                      for (final d in _fitness)
                        DateFormat.MMMd(locale).format(d.date),
                    ],
                    labelEvery: (_fitness.length / 4).ceil(),
                    showAverage: false,
                    formatValue: (v) => v.toStringAsFixed(0),
                  ),
                ),
                const SizedBox(height: 12),
                ChartLegend(
                  series: series,
                  hidden: _hiddenFitness,
                  onToggle: (label) => setState(
                    () => _hiddenFitness.contains(label)
                        ? _hiddenFitness.remove(label)
                        : _hiddenFitness.add(label),
                  ),
                ),
                const SizedBox(height: 8),
                _hint(l10n.anSportFitnessHint),
              ],
            ),
    );
  }

  // --- 2. where the load comes from ---------------------------------------

  Widget _loadSourceCard(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final order = [
      LoadSport.swim,
      LoadSport.ride,
      LoadSport.run,
      LoadSport.other,
    ];
    final used = [
      for (final s in order)
        if (_weekLoads.any((w) => (w[s] ?? 0) > 0)) s,
    ];
    final totals = {
      for (final s in used)
        s: _weekLoads.fold<double>(0, (a, w) => a + (w[s] ?? 0)),
    };
    final grand = totals.values.fold<double>(0, (a, b) => a + b);

    String detail() {
      if (_selectedLoadBucket < 0) {
        return [
          for (final s in used)
            l10n.anShareEntry(
              _sportName(l10n, s),
              (totals[s]! / grand * 100).round(),
            ),
        ].join(' · ');
      }
      final w = _weekLoads[_selectedLoadBucket];
      final total = w.values.fold<double>(0, (a, b) => a + b);
      return '${l10n.anLoadWeekOf(DateFormat.MMMd(locale).format(_weekStarts[_selectedLoadBucket]), total.round())}\n'
          '${[for (final s in used)
            if ((w[s] ?? 0) > 0) '${_sportName(l10n, s)} ${w[s]!.round()}'].join(' · ')}';
    }

    return SectionCard(
      icon: Icons.donut_small_outlined,
      title: l10n.anLoadSourceTitle,
      child: used.isEmpty
          ? _empty(l10n.noDataCachedForRange)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(detail(), style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                _hint(l10n.anLoadSourceTap),
                const SizedBox(height: 12),
                StackedBarChart(
                  bars: [
                    for (var i = 0; i < _weekStarts.length; i++)
                      StackedBar(
                        label: DateFormat.Md(locale).format(_weekStarts[i]),
                        values: [for (final s in used) _weekLoads[i][s] ?? 0],
                      ),
                  ],
                  colors: [for (final s in used) _sportColor(s)],
                  selectedIndex: _selectedLoadBucket < 0
                      ? null
                      : _selectedLoadBucket,
                  onSelect: (i) => setState(
                    () =>
                        _selectedLoadBucket = _selectedLoadBucket == i ? -1 : i,
                  ),
                  labelEvery: (_weekStarts.length / 6).ceil().clamp(1, 12),
                ),
                const SizedBox(height: 12),
                StackedLegend(
                  labels: [for (final s in used) _sportName(l10n, s)],
                  colors: [for (final s in used) _sportColor(s)],
                ),
              ],
            ),
    );
  }

  /// [setState] for the extensions in the part files, which may not call
  /// the protected member themselves.
  void _update(VoidCallback fn) => setState(fn);
}
