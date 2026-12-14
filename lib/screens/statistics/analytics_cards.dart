part of 'analytics_screen.dart';

/// The intensity distribution, load safety and aerobic cards.
extension _AnalyticsCards on _AnalyticsScreenState {
  // --- 3. intensity distribution ------------------------------------------

  String _modelName(AppLocalizations l10n, DistributionModel? m) => switch (m) {
    DistributionModel.polarized => l10n.anModelPolarized,
    DistributionModel.pyramidal => l10n.anModelPyramidal,
    DistributionModel.threshold => l10n.anModelThreshold,
    DistributionModel.highIntensity => l10n.anModelHigh,
    null => l10n.anModelUnknown,
  };

  void _openIntensityOptions(AppLocalizations l10n) => _openOptions(
    l10n.anIntensityTitle,
    l10n.chartOptionsView,
    (apply) => SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, label: Text(l10n.anWeekly)),
        ButtonSegment(value: true, label: Text(l10n.anMonthly)),
      ],
      selected: {_monthly},
      onSelectionChanged: (sel) {
        apply(() => _monthly = sel.first);
        _load();
      },
    ),
  );

  Widget _intensityCard(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    final colors = [scheme.primary, scheme.tertiary, scheme.error];

    // Over the whole range a few hours of zone data is enough to name a model.
    final selected = _selectedIntensityBucket < 0
        ? _intensityTotal
        : _intensity[_selectedIntensityBucket];
    const minSeconds = 3600;
    final model = selected.model(minSeconds: minSeconds);
    final pi = selected.polarizationIndex(minSeconds: minSeconds);
    String pct(int v) => selected.total == 0
        ? '0'
        : (v / selected.total * 100).round().toString();
    final period = _selectedIntensityBucket < 0
        ? l10n.anRangeOverall
        : DateFormat(
            _monthly ? 'MMM yyyy' : 'MMM d',
            locale,
          ).format(selected.start);

    return SectionCard(
      icon: Icons.stacked_bar_chart,
      title: l10n.anIntensityTitle,
      onLongPress: () => _openIntensityOptions(l10n),
      trailing: ChartOptionsButton(
        summary: _monthly ? l10n.anMonthly : l10n.anWeekly,
        onPressed: () => _openIntensityOptions(l10n),
      ),
      child: _intensityTotal.isEmpty
          ? _empty(l10n.noDataCachedForRange)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.anIntensityPeriod(period, _modelName(l10n, model)),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (!selected.isEmpty)
                      l10n.anIntensitySplit(
                        int.parse(pct(selected.low)),
                        int.parse(pct(selected.moderate)),
                        int.parse(pct(selected.high)),
                      ),
                    if (pi != null)
                      l10n.anPolarizationIndex(pi.toStringAsFixed(2)),
                  ].join(' · '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                StackedBarChart(
                  normalize: true,
                  bars: [
                    for (final b in _intensity)
                      StackedBar(
                        label: DateFormat(
                          _monthly ? 'MMM' : 'M/d',
                          locale,
                        ).format(b.start),
                        values: [
                          b.low.toDouble(),
                          b.moderate.toDouble(),
                          b.high.toDouble(),
                        ],
                      ),
                  ],
                  colors: colors,
                  selectedIndex: _selectedIntensityBucket < 0
                      ? null
                      : _selectedIntensityBucket,
                  onSelect: (i) => _update(
                    () => _selectedIntensityBucket =
                        _selectedIntensityBucket == i ? -1 : i,
                  ),
                  labelEvery: (_intensity.length / 6).ceil().clamp(1, 12),
                ),
                const SizedBox(height: 12),
                StackedLegend(
                  labels: [
                    l10n.anZoneEasy,
                    l10n.anZoneThreshold,
                    l10n.anZoneHard,
                  ],
                  colors: colors,
                ),
                const SizedBox(height: 8),
                _hint(l10n.anIntensityHint),
                if (selected.sessionsWithoutZones > 0) ...[
                  const SizedBox(height: 4),
                  _hint(l10n.anSessionsNoZones(selected.sessionsWithoutZones)),
                ],
              ],
            ),
    );
  }

  // --- 4. load safety ------------------------------------------------------

  Widget _safetyCard(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    LoadSafetyDay? last(double? Function(LoadSafetyDay) pick) {
      for (var i = _safety.length - 1; i >= 0; i--) {
        if (pick(_safety[i]) != null) return _safety[i];
      }
      return null;
    }

    final lastAcwr = last((d) => d.acwr)?.acwr;
    final lastRamp = last((d) => d.rampRate)?.rampRate;
    final lastMono = last((d) => d.monotony)?.monotony;
    final lastStrain = last((d) => d.strain)?.strain;

    Widget tile(
      String label,
      String value,
      RiskLevel? risk,
      _SafetyMetric? metric, {
      bool uniform = false,
    }) {
      final color = _riskColor(risk);
      final active = metric != null && metric == _metric;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: metric == null ? null : () => _update(() => _metric = metric),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: color.withValues(alpha: active ? 0.18 : 0.08),
              border: Border.all(
                color: active ? color : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall,
                  maxLines: 1,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (risk != null)
                  Text(
                    _riskLabel(l10n, risk, uniform: uniform),
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: color),
                    maxLines: 1,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    String fmt(double? v, int digits) =>
        v == null ? '–' : v.toStringAsFixed(digits);

    final (values, band, bandText) = switch (_metric) {
      _SafetyMetric.acwr => (
        [for (final d in _safety) d.acwr],
        const ChartBand(low: 0.8, high: 1.3, color: DesignData.safeBand),
        l10n.anAcwrBands,
      ),
      _SafetyMetric.ramp => (
        [for (final d in _safety) d.rampRate],
        const ChartBand(low: 0, high: 5, color: DesignData.safeBand),
        l10n.anRampBands,
      ),
      _SafetyMetric.monotony => (
        [for (final d in _safety) d.monotony],
        const ChartBand(low: 0, high: 1.5, color: DesignData.safeBand),
        l10n.anMonotonyBands,
      ),
    };
    final metricName = switch (_metric) {
      _SafetyMetric.acwr => l10n.anAcwr,
      _SafetyMetric.ramp => l10n.anRamp,
      _SafetyMetric.monotony => l10n.anMonotony,
    };
    final hasChart = values.any((v) => v != null);
    final scheme = Theme.of(context).colorScheme;

    return SectionCard(
      icon: Icons.health_and_safety_outlined,
      title: l10n.anSafetyTitle,
      child: _safety.isEmpty
          ? _empty(l10n.noDataCachedForRange)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    tile(
                      l10n.anAcwr,
                      fmt(lastAcwr, 2),
                      lastAcwr == null ? null : acwrRisk(lastAcwr),
                      _SafetyMetric.acwr,
                    ),
                    const SizedBox(width: 8),
                    tile(
                      l10n.anRamp,
                      fmt(lastRamp, 1),
                      lastRamp == null ? null : rampRisk(lastRamp),
                      _SafetyMetric.ramp,
                    ),
                    const SizedBox(width: 8),
                    tile(
                      l10n.anMonotony,
                      fmt(lastMono, 2),
                      lastMono == null ? null : monotonyRisk(lastMono),
                      _SafetyMetric.monotony,
                      uniform: true,
                    ),
                    const SizedBox(width: 8),
                    tile(l10n.anStrain, fmt(lastStrain, 0), null, null),
                  ],
                ),
                const SizedBox(height: 16),
                if (!hasChart)
                  _empty(
                    _metric == _SafetyMetric.acwr
                        ? l10n.anSafetyNeedHistory
                        : l10n.noDataCachedForRange,
                  )
                else
                  SizedBox(
                    height: 180,
                    child: MetricLineChart(
                      key: ValueKey('safety-$_metric-$_days'),
                      series: [
                        ChartSeries(
                          label: metricName,
                          color: scheme.primary,
                          values: values,
                          fill: true,
                        ),
                      ],
                      labels: [
                        for (final d in _safety)
                          DateFormat.MMMd(locale).format(d.date),
                      ],
                      labelEvery: (_safety.length / 4).ceil(),
                      showAverage: false,
                      zeroLine: _metric == _SafetyMetric.ramp,
                      band: band,
                      formatValue: (v) => v.toStringAsFixed(
                        _metric == _SafetyMetric.ramp ? 1 : 2,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                _hint(bandText),
              ],
            ),
    );
  }

  // --- 5. aerobic base -----------------------------------------------------

  void _openAerobicOptions(AppLocalizations l10n, List<LoadSport> present) =>
      _openOptions(
        l10n.anAerobicTitle,
        l10n.chartOptionsSport,
        (apply) => SegmentedButton<LoadSport>(
          showSelectedIcon: false,
          segments: [
            for (final sp in present)
              ButtonSegment(value: sp, label: Text(_sportName(l10n, sp))),
          ],
          selected: {_aerobicSport},
          onSelectionChanged: (sel) => apply(() => _aerobicSport = sel.first),
        ),
      );

  Widget _aerobicCard(BuildContext context, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final scheme = Theme.of(context).colorScheme;
    final sessions = [
      for (final s in _aerobic)
        if (s.sport == _aerobicSport) s,
    ];
    final dates = [for (final s in sessions) s.date];
    final ef = [for (final s in sessions) s.efficiencyFactor];
    final dec = [for (final s in sessions) s.decoupling];
    final trend = linearTrend(dates, ef);
    final hasEf = ef.any((v) => v != null);
    final hasDec = dec.any((v) => v != null);

    String trendText() {
      if (trend == null) return '';
      final mean =
          ef.whereType<double>().fold<double>(0, (a, b) => a + b) /
          ef.whereType<double>().length;
      final pct = trend.slopePer30Days / mean * 100;
      if (pct.abs() < 0.5) return l10n.anEfTrendFlat;
      return l10n.anEfTrend('${pct > 0 ? '+' : ''}${pct.toStringAsFixed(1)}');
    }

    final latestDec = dec.lastWhere((v) => v != null, orElse: () => null);
    final labels = [for (final d in dates) DateFormat.MMMd(locale).format(d)];
    final present = [
      for (final s in [LoadSport.ride, LoadSport.run])
        if (_aerobic.any((a) => a.sport == s)) s,
    ];

    return SectionCard(
      icon: Icons.favorite_border,
      title: l10n.anAerobicTitle,
      onLongPress: present.length < 2
          ? null
          : () => _openAerobicOptions(l10n, present),
      trailing: present.length < 2
          ? null
          : ChartOptionsButton(
              summary: _sportName(l10n, _aerobicSport),
              onPressed: () => _openAerobicOptions(l10n, present),
            ),
      child: _aerobic.isEmpty
          ? _empty(l10n.anAerobicEmpty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _hint(l10n.anAerobicHint),
                const SizedBox(height: 12),
                if (sessions.isEmpty)
                  _empty(l10n.anAerobicEmpty)
                else ...[
                  Text(
                    [
                      l10n.anAerobicSessions(sessions.length),
                      if (trend != null) trendText(),
                      if (latestDec != null)
                        l10n.anLatestDecoupling(latestDec.toStringAsFixed(1)),
                    ].join(' · '),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (hasEf) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.anEfTitle,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 160,
                      child: MetricLineChart(
                        key: ValueKey('ef-$_aerobicSport-$_days'),
                        series: [
                          ChartSeries(
                            label: l10n.anEfTitle,
                            color: scheme.tertiary,
                            values: ef,
                            average: false,
                          ),
                          if (trend != null)
                            ChartSeries(
                              label: l10n.anEfTitle,
                              color: scheme.onSurfaceVariant,
                              strokeWidth: 1.4,
                              opacity: 0.7,
                              average: false,
                              values: [for (final d in dates) trend.at(d)],
                            ),
                        ],
                        labels: labels,
                        labelEvery: (labels.length / 4).ceil().clamp(1, 99),
                        showAverage: false,
                        smooth: false,
                        formatValue: (v) => v.toStringAsFixed(2),
                      ),
                    ),
                  ],
                  if (hasDec) ...[
                    const SizedBox(height: 16),
                    Text(
                      l10n.anDecouplingTitle,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 160,
                      child: MetricLineChart(
                        key: ValueKey('dec-$_aerobicSport-$_days'),
                        series: [
                          ChartSeries(
                            label: l10n.anDecouplingTitle,
                            color: _riskColor(
                              latestDec == null
                                  ? null
                                  : decouplingRisk(latestDec),
                            ),
                            values: dec,
                            average: false,
                          ),
                        ],
                        labels: labels,
                        labelEvery: (labels.length / 4).ceil().clamp(1, 99),
                        showAverage: false,
                        smooth: false,
                        zeroLine: true,
                        band: const ChartBand(
                          low: -5,
                          high: 5,
                          color: DesignData.safeBand,
                        ),
                        formatValue: (v) => '${v.toStringAsFixed(1)}%',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _hint(l10n.anDecouplingBands),
                  ],
                ],
              ],
            ),
    );
  }
}
