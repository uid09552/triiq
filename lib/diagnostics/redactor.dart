/// Strips secrets and personal data from text before it reaches the local
/// diagnostics log (and so before it can be shared): API keys, OAuth tokens,
/// LLM prompt text, health values and identifiers.
///
/// Deliberately aggressive — a diagnostics file is for finding crashes, not
/// for reading what the athlete trained or asked the AI trainer.
class Redactor {
  const Redactor._();

  static const mark = '[redacted]';

  /// Health and training values logged as `name: 123` or `"name":123`.
  static const _valueKeys =
      'ctl|atl|hrv|rhr|resting_?hr|weight|body_?fat|sleep_?secs|sleep_?score|'
      'heart_?rate|avg_?hr|max_?hr|watts|power|ftp|lthr|vo2_?max|spo2|'
      'readiness|soreness|fatigue|kcal|calories|blood_?pressure|'
      'systolic|diastolic|glucose|lactate|mood|stress|steps';

  static final _rules = <(RegExp, String Function(Match))>[
    // `Authorization: <anything to end of line>`.
    (
      RegExp(
        r'(authorization|x-api-key|proxy-authorization)\s*[:=]\s*[^\r\n]*',
        caseSensitive: false,
      ),
      (m) => '${m[1]}: $mark',
    ),
    // Bearer / Basic / Token credentials anywhere.
    (
      RegExp(r'\b(Bearer|Basic|Token)\s+[A-Za-z0-9._~+/=\-]{6,}'),
      (m) => '${m[1]} $mark',
    ),
    // key=value / "key": "value" for secret-ish names.
    (
      RegExp(
        r'''(["']?(?:api[_-]?key|access[_-]?token|refresh[_-]?token|id[_-]?token|'''
        r'''token|secret|client[_-]?secret|password|passwd|code[_-]?verifier)["']?'''
        r'''\s*[:=]\s*)(?:"(?:[^"\\]|\\.)*"|'[^']*'|[^\s"',;&}\]]+)''',
        caseSensitive: false,
      ),
      (m) => '${m[1]}$mark',
    ),
    // LLM prompt / message text in JSON-ish dumps.
    (
      RegExp(
        r'''(["'](?:prompt|content|messages?|system|instructions?|input|text|query|question|answer|reply)["']\s*:\s*)(?:"(?:[^"\\]|\\.)*"|\[[^\]]*\])''',
        caseSensitive: false,
      ),
      (m) => '${m[1]}"$mark"',
    ),
    // Provider key shapes (sk-..., sk-ant-..., ghp_...).
    (
      RegExp(r'\b(?:sk|pk|ghp|gho|xox[bap])[-_][A-Za-z0-9_\-]{12,}'),
      (_) => mark,
    ),
    // Health values by name.
    (
      RegExp(
        '(["\']?\\b(?:$_valueKeys)["\']?\\s*[:=]\\s*)-?\\d+(?:[.,]\\d+)?',
        caseSensitive: false,
      ),
      (m) => '${m[1]}$mark',
    ),
    // E-mail addresses.
    (RegExp(r'[\w.+\-]+@[\w\-]+(?:\.[\w\-]+)+'), (_) => mark),
    // Intervals.icu athlete ids in URLs (`i123456`).
    (RegExp(r'(?<=/athlete/)i?\d+|\bi\d{4,}\b'), (_) => 'i[id]'),
    // Any other long opaque token (hex, base64url, JWT parts).
    (RegExp(r'\b[A-Za-z0-9_\-]{32,}\b'), (_) => mark),
  ];

  static String redact(String text) {
    var out = text;
    for (final (pattern, replace) in _rules) {
      out = out.replaceAllMapped(pattern, replace);
    }
    return out;
  }
}
