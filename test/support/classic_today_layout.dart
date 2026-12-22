import 'package:triiq/screens/today/today_layout_settings.dart';

/// Shows the sections that are off by default (This week, ribbon, load
/// tiles, today's activities) instead of the home cards, for tests of them.
Future<void> useClassicTodayLayout() async {
  final layout = TodayLayoutSettings.instance;
  for (final section in const [
    TodaySection.weekGoals,
    TodaySection.latestActivity,
    TodaySection.upcoming,
  ]) {
    await layout.setVisible(section, false);
  }
  for (final section in const [
    TodaySection.thisWeek,
    TodaySection.weekRibbon,
    TodaySection.progress,
    TodaySection.metrics,
    TodaySection.activities,
  ]) {
    await layout.setVisible(section, true);
  }
}
