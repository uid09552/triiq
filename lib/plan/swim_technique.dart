/// Freestyle technique drills and sets for advanced and specialist swimmers
/// (`okf-drill` / `okf-swimset` blocks in docs/okf.md §5.4) and the text
/// they render to. Pure.
library;

/// The technique level of a goal; [basic] is the engine's one-drill session.
enum SwimLevel { basic, advanced, specialist }

/// Threshold pace (seconds per 100 m) assumed when sizing a set.
const _pace = {SwimLevel.advanced: 105.0, SwimLevel.specialist: 90.0};

/// Intensity at and above which time counts as hard.
const _hardPct = 90;

/// The easy swim that fills left-over time.
const _fillMetres = 200;
const _fillPct = 80;
const _fillRest = 15;

SwimLevel _level(Object? value) {
  final level = SwimLevel.values.asNameMap()[value];
  if (level == null || level == SwimLevel.basic) {
    throw FormatException('Unknown swim level "$value".');
  }
  return level;
}

String _string(Map<String, dynamic> json, String key) {
  final v = json[key];
  if (v is! String || v.trim().isEmpty) {
    throw FormatException('Missing "$key".');
  }
  return v;
}

/// A drill's or set's words in one language. Sets have no [how], [cue],
/// [fault] or [progression].
class TechniqueText {
  const TechniqueText({
    required this.name,
    required this.purpose,
    required this.when,
    this.how = '',
    this.cue = '',
    this.fault = '',
    this.progression = '',
  });

  final String name;
  final String purpose;
  final String how;
  final String cue;
  final String fault;
  final String progression;
  final String when;

  factory TechniqueText.fromJson(
    Map<String, dynamic> json, {
    required bool drill,
  }) => TechniqueText(
    name: _string(json, 'name'),
    purpose: _string(json, 'purpose'),
    when: _string(json, 'when'),
    how: drill ? _string(json, 'how') : '',
    cue: drill ? _string(json, 'cue') : '',
    fault: drill ? _string(json, 'fault') : '',
    progression: drill ? _string(json, 'progression') : '',
  );
}

Map<String, TechniqueText> _texts(
  Map<String, dynamic> json, {
  required bool drill,
}) => {
  for (final lang in const ['en', 'de'])
    if (json[lang] != null)
      lang: TechniqueText.fromJson(
        json[lang] as Map<String, dynamic>,
        drill: drill,
      ),
};

class SwimDrill {
  const SwimDrill({
    required this.id,
    required this.levels,
    required this.equipment,
    required this.shoulderLoad,
    required this.step,
    required this.texts,
  });

  final String id;
  final Set<SwimLevel> levels;

  /// `snorkel`, `fins`, `paddles`, `pull buoy`, `ankle band`,
  /// `tempo trainer`.
  final List<String> equipment;

  /// `low`, `medium` or `high`.
  final String shoulderLoad;

  /// The short English name used in workout steps.
  final String step;
  final Map<String, TechniqueText> texts;

  /// The words in [language], English when there is none.
  TechniqueText text(String language) => texts[language] ?? texts['en']!;

  factory SwimDrill.fromJson(Map<String, dynamic> json) {
    final texts = _texts(json, drill: true);
    if (texts['en'] == null) throw const FormatException('Missing "en".');
    return SwimDrill(
      id: _string(json, 'id'),
      levels: {for (final l in json['levels'] as List) _level(l)},
      equipment: (json['equipment'] as List).cast<String>(),
      shoulderLoad: _string(json, 'shoulderLoad'),
      step: _string(json, 'step'),
      texts: texts,
    );
  }
}

class SwimSetStep {
  const SwimSetStep({
    required this.metres,
    required this.pct,
    this.drill,
    this.text,
  });

  final int metres;
  final int pct;
  final String? drill;
  final String? text;

  factory SwimSetStep.fromJson(Map<String, dynamic> json) {
    final metres = (json['m'] as num).toInt();
    final pct = (json['pct'] as num).toInt();
    if (metres <= 0 || pct <= 0) {
      throw const FormatException('A step needs metres and a pct.');
    }
    final drill = json['drill'] as String?;
    final text = json['text'] as String?;
    if (drill == null && text == null) {
      throw const FormatException('A step needs a drill or a text.');
    }
    return SwimSetStep(metres: metres, pct: pct, drill: drill, text: text);
  }
}

class SwimSetBlock {
  const SwimSetBlock({
    required this.reps,
    required this.min,
    required this.max,
    required this.rest,
    required this.steps,
  });

  final int reps;
  final int min;
  final int max;

  /// Seconds after each repeat.
  final int rest;
  final List<SwimSetStep> steps;

  factory SwimSetBlock.fromJson(Map<String, dynamic> json) {
    final reps = (json['reps'] as num).toInt();
    final min = (json['min'] as num).toInt();
    final max = (json['max'] as num).toInt();
    final steps = [
      for (final s in json['steps'] as List)
        SwimSetStep.fromJson(s as Map<String, dynamic>),
    ];
    if (min < 1 || reps < min || reps > max || steps.isEmpty) {
      throw const FormatException('Bad block.');
    }
    return SwimSetBlock(
      reps: reps,
      min: min,
      max: max,
      rest: (json['rest'] as num).toInt(),
      steps: steps,
    );
  }
}

class SwimSet {
  const SwimSet({
    required this.id,
    required this.order,
    required this.level,
    required this.load,
    required this.blocks,
    required this.texts,
  });

  final String id;

  /// Place in the level's rotation.
  final int order;
  final SwimLevel level;

  /// Shoulder load: `low`, `medium` or `high`.
  final String load;

  /// Warm-up first, cool-down last.
  final List<SwimSetBlock> blocks;
  final Map<String, TechniqueText> texts;

  TechniqueText text(String language) => texts[language] ?? texts['en']!;

  Set<String> get drillIds => {
    for (final b in blocks)
      for (final s in b.steps) ?s.drill,
  };

  factory SwimSet.fromJson(Map<String, dynamic> json) {
    final texts = _texts(json, drill: false);
    if (texts['en'] == null) throw const FormatException('Missing "en".');
    final blocks = [
      for (final b in json['blocks'] as List)
        SwimSetBlock.fromJson(b as Map<String, dynamic>),
    ];
    if (blocks.length < 3) throw const FormatException('Too few blocks.');
    return SwimSet(
      id: _string(json, 'id'),
      order: (json['order'] as num).toInt(),
      level: _level(json['level']),
      load: _string(json, 'load'),
      blocks: blocks,
      texts: texts,
    );
  }
}

/// The sets of [level], in rotation order.
List<SwimSet> swimSetsFor(Iterable<SwimSet> sets, SwimLevel level) => [
  for (final s in sets)
    if (s.level == level) s,
]..sort((a, b) => a.order.compareTo(b.order));

/// Template id of a plan session built from a technique set.
String swimSetTemplateId(String id) => 'swimset.$id';

String? swimSetIdOf(String templateId) =>
    templateId.startsWith('swimset.') ? templateId.substring(8) : null;

/// A set sized for a session.
typedef RenderedSwimSet = ({
  String description,
  int minutes,
  double hardShare,
  int metres,
  List<String> drillIds,
  double seconds,
});

/// [set] sized towards [targetMinutes]: repeats are cut or added within
/// their limits, left-over time becomes easy 200s before the cool-down.
/// The text is English, like all engine text, with distances in `mtr` and no
/// digits in any step's words.
RenderedSwimSet renderSwimSet(
  SwimSet set,
  Map<String, SwimDrill> drills,
  int targetMinutes,
) {
  final pace = _pace[set.level]!;
  double swim(int metres, int pct) => metres / 100 * pace / (pct / 100);
  double repSeconds(SwimSetBlock b) =>
      b.steps.fold(0.0, (s, x) => s + swim(x.metres, x.pct)) + b.rest;

  final blocks = set.blocks;
  final reps = [for (final b in blocks) b.reps];
  double total() {
    var t = 0.0;
    for (var i = 0; i < blocks.length; i++) {
      t += reps[i] * repSeconds(blocks[i]);
    }
    return t;
  }

  final target = targetMinutes * 60.0;
  var changed = true;
  while (changed && total() > target) {
    changed = false;
    for (var i = blocks.length - 1; i >= 0 && total() > target; i--) {
      if (reps[i] > blocks[i].min) {
        reps[i]--;
        changed = true;
      }
    }
  }
  changed = true;
  while (changed) {
    changed = false;
    for (var i = 0; i < blocks.length; i++) {
      if (reps[i] < blocks[i].max &&
          total() + repSeconds(blocks[i]) <= target) {
        reps[i]++;
        changed = true;
      }
    }
  }
  final fill = swim(_fillMetres, _fillPct) + _fillRest;
  final left = target - total();
  final fills = left > 0 ? ((left + fill / 2) / fill).floor() : 0;

  final sized = <(int, SwimSetBlock)>[
    for (var i = 0; i < blocks.length; i++) (reps[i], blocks[i]),
  ];
  if (fills > 0) {
    sized.insert(sized.length - 1, (
      fills,
      const SwimSetBlock(
        reps: 1,
        min: 1,
        max: 1,
        rest: _fillRest,
        steps: [
          SwimSetStep(
            metres: _fillMetres,
            pct: _fillPct,
            text: 'easy, keep the new feel',
          ),
        ],
      ),
    ));
  }

  final lines = <String>['Technique focus: ${set.text('en').name}.'];
  final used = <String>[];
  var seconds = 0.0, hard = 0.0;
  var metres = 0;
  for (final (n, block) in sized) {
    final indent = n > 1 ? '  ' : '';
    if (n > 1) lines.add('${n}x');
    for (final step in block.steps) {
      final drill = drills[step.drill];
      var words = step.text ?? '';
      if (drill != null) {
        if (!used.contains(drill.id)) used.add(drill.id);
        words = drill.equipment.isEmpty
            ? drill.step
            : '${drill.step} (${drill.equipment.join(', ')})';
      }
      lines.add('$indent- ${step.metres}mtr ${step.pct}% Pace $words');
      final s = n * swim(step.metres, step.pct);
      seconds += s;
      if (step.pct >= _hardPct) hard += s;
      metres += n * step.metres;
    }
    if (block.rest > 0) lines.add('$indent- ${block.rest}s rest');
    seconds += n * block.rest;
  }
  return (
    description: lines.join('\n'),
    minutes: targetMinutes,
    hardShare: seconds == 0 ? 0.0 : hard / seconds,
    metres: metres,
    drillIds: used,
    seconds: seconds,
  );
}
