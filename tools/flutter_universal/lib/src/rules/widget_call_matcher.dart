/// Represents a balanced-parenthesis constructor or function call in
/// sanitized Dart source text.
class WidgetCallMatch {
  /// Creates a match record.
  const WidgetCallMatch({
    required this.name,
    required this.startOffset,
    required this.argsText,
  });

  /// Matched identifier (e.g. `Container`, `GridView.count`).
  final String name;

  /// Character offset of the start of [name] in the source string.
  final int startOffset;

  /// Text inside the outermost `(...)` of this call.
  final String argsText;
}

/// Finds balanced-paren calls to any widget/constructor in [names] within
/// [sanitized] Dart source text.
List<WidgetCallMatch> findWidgetCalls(
  String sanitized,
  Set<String> names,
) {
  final matches = <WidgetCallMatch>[];
  final escaped = names.map(RegExp.escape).join('|');
  final pattern = RegExp('(?<![A-Za-z0-9_\\.])($escaped)\\s*\\(');

  for (final m in pattern.allMatches(sanitized)) {
    final name = m.group(1)!;
    final openParen = m.end - 1;
    final closeParen = _findMatchingParen(sanitized, openParen);
    if (closeParen == -1) continue;
    matches.add(WidgetCallMatch(
      name: name,
      startOffset: m.start,
      argsText: sanitized.substring(openParen + 1, closeParen),
    ));
  }
  return matches;
}

int _findMatchingParen(String text, int openIndex) {
  var depth = 0;
  for (var i = openIndex; i < text.length; i++) {
    final ch = text.codeUnitAt(i);
    if (ch == 40 /* ( */) {
      depth++;
    } else if (ch == 41 /* ) */) {
      depth--;
      if (depth == 0) return i;
    }
  }
  return -1;
}
