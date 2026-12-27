import 'package:material_ui/material_ui.dart';

/// A single choice as a segmented button, or as wrapping chips when the
/// labels don't fit their segments, so no word is ever broken.
class AdaptiveChoice<T> extends StatelessWidget {
  const AdaptiveChoice({
    required this.choiceKey,
    required this.values,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.showSelectedIcon = true,
  }) : super(key: null);

  /// Key of the button or chip group.
  final Key choiceKey;
  final List<T> values;
  final String Function(T) label;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool showSelectedIcon;

  /// Segment padding, and the check mark with its gap.
  static const _padding = 32.0;
  static const _icon = 26.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final style = Theme.of(context).textTheme.labelLarge;
      final scaler = MediaQuery.textScalerOf(context);
      var widest = 0.0;
      for (final value in values) {
        final painter = TextPainter(
          text: TextSpan(text: label(value), style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
        )..layout();
        if (painter.width > widest) widest = painter.width;
        painter.dispose();
      }
      final needed = widest + _padding + (showSelectedIcon ? _icon : 0);
      if (needed * values.length <= constraints.maxWidth) {
        return SegmentedButton<T>(
          key: choiceKey,
          showSelectedIcon: showSelectedIcon,
          segments: [
            for (final value in values)
              ButtonSegment(value: value, label: Text(label(value))),
          ],
          selected: {selected},
          onSelectionChanged: (s) => onSelected(s.first),
        );
      }
      return Wrap(
        key: choiceKey,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in values)
            ChoiceChip(
              label: Text(label(value)),
              selected: value == selected,
              onSelected: (_) => onSelected(value),
            ),
        ],
      );
    },
  );
}
