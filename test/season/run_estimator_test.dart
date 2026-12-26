import 'package:flutter_test/flutter_test.dart';
import 'package:triiq/season/run_estimator.dart';

final today = DateTime(2026, 6, 1);
DateTime ago(int days) => DateTime(2026, 6, 1 - days);

RunEffort race(double metres, double seconds, int days, [String? id]) =>
    RunEffort(
      metres: metres,
      seconds: seconds,
      date: ago(days),
      activityId: id,
      isRace: true,
    );

RunEffort split(double metres, double seconds, int days) =>
    RunEffort(metres: metres, seconds: seconds, date: ago(days));

void main() {
  test('an easy 10 km split does not beat a recent 5 km race', () {
    final e = estimateRun(
      metres: 10000,
      today: today,
      races: [race(5000, 1200, 30)],
      efforts: [split(10000, 3300, 10)],
    )!;
    expect(e.seconds, closeTo(2502, 2));
    expect(e.likelySubmaximal, isFalse);
    expect(
      e.evidence.firstWhere((x) => x.kind == RunEvidenceKind.training).used,
      isFalse,
    );
  });

  test('a faster recent split over the distance caps the estimate', () {
    final e = estimateRun(
      metres: 10000,
      today: today,
      races: [race(5000, 1200, 30)],
      efforts: [split(10000, 2450, 20)],
    )!;
    expect(e.seconds, lessThanOrEqualTo(2450));
  });

  test('an easy split alone is blended with the threshold pace', () {
    final e = estimateRun(
      metres: 5000,
      today: today,
      efforts: [split(5000, 1500, 10)],
      thresholdSpeed: 3.7,
    )!;
    expect(e.seconds, closeTo(1432, 4));
    expect(e.likelySubmaximal, isTrue);
    expect(e.confidence, EstimateConfidence.low);
    expect(e.low, lessThan(e.seconds));
    expect(e.high, greaterThan(e.seconds));
  });

  test('critical speed only speaks for 5 km', () {
    final five = estimateRun(
      metres: 5000,
      today: today,
      criticalSpeed: 4,
      dPrime: 200,
    )!;
    expect(five.seconds, closeTo(1200, 0.01));
    expect(
      estimateRun(metres: 10000, today: today, criticalSpeed: 4, dPrime: 200),
      isNull,
    );
  });

  test('personal exponent is shrunk and clamped', () {
    expect(personalExponent(const []), 1.06);
    expect(
      personalExponent([race(5000, 1200, 30), race(10000, 2600, 40)]),
      closeTo(1.0785, 0.0005),
    );
    expect(
      personalExponent([race(5000, 1200, 30), race(10000, 3600, 40)]),
      1.12,
    );
    expect(
      personalExponent([race(5000, 1200, 30), race(10000, 2000, 40)]),
      1.03,
    );
  });

  test('a GPS glitch far faster than the threshold is ignored', () {
    final e = estimateRun(
      metres: 5000,
      today: today,
      efforts: [split(2900, 600, 5)],
      thresholdSpeed: 3.7,
    )!;
    expect(e.evidence.any((x) => x.kind == RunEvidenceKind.training), isFalse);
  });

  test('the range narrows with a fresh race and widens after misses', () {
    final raced = estimateRun(
      metres: 5000,
      today: today,
      races: [race(5000, 1200, 20)],
    )!;
    final trained = estimateRun(
      metres: 5000,
      today: today,
      efforts: [split(5000, 1200, 20)],
    )!;
    double width(RunEstimate e) => (e.high - e.low) / e.seconds;
    expect(width(raced), lessThan(width(trained)));
    expect(raced.confidence, EstimateConfidence.high);

    final missed = estimateRun(
      metres: 5000,
      today: today,
      races: [race(5000, 1200, 20)],
      backtest: const RunBacktest(count: 3, meanAbsError: 0.08, bias: 0),
    )!;
    expect(width(missed), greaterThan(width(raced)));
    expect(missed.low, lessThan(missed.seconds));
  });

  test('the back-test never sees the race itself or later efforts', () {
    final races = [race(5000, 1200, 100, 'a'), race(10000, 2520, 40, 'b')];
    final efforts = [split(5000, 1230, 120)];
    final before = backtestRuns(races: races, efforts: efforts)!;
    final after = backtestRuns(
      races: races,
      efforts: [...efforts, split(10000, 1800, 2), split(5000, 900, 1)],
    )!;
    expect(before.count, 2);
    expect(after.count, before.count);
    expect(after.meanAbsError, before.meanAbsError);
    expect(after.bias, before.bias);
    expect(backtestRuns(races: [races.first], efforts: const []), isNull);
  });
}
