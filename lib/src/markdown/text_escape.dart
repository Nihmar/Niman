/// Text that must reach a note as the words it is, never as syntax: a
/// book's text (#280), a passage quoted from a PDF or a book (#284).
///
/// Every character Markdown or the app's own extensions would read is
/// escaped — `#tag`, `$math$`, `[[link]]`, `==mark==`, `*`, `|`… — and a
/// line that would open a list keeps its first character escaped.
library;

/// [text] with every character Markdown or the app's extensions would
/// read as syntax escaped.
///
/// A walk of the text rather than a [RegExp]: a book is megabytes of it, and
/// opening one waits for every character.
String escapeMarkdownText(String text) {
  StringBuffer? out;
  var from = 0;
  for (var at = 0; at < text.length; at++) {
    if (!_isSyntax(text.codeUnitAt(at))) continue;
    (out ??= StringBuffer())
      ..write(text.substring(from, at))
      ..write(r'\');
    from = at;
  }
  if (out == null) return text;
  return (out..write(text.substring(from))).toString();
}

/// Whether [unit] is one of the characters [escapeMarkdownText] escapes.
bool _isSyntax(int unit) => switch (unit) {
  0x5C ||
  0x60 ||
  0x2A ||
  0x5F ||
  0x5B ||
  0x5D ||
  0x3C ||
  0x3E => true, // \`*_[]<>
  0x23 ||
  0x24 ||
  0x7C ||
  0x7E ||
  0x3D ||
  0x5E ||
  0x26 ||
  0x21 => true, // #$|~=^&!
  _ => false,
};

/// [text], where a line opening a block would open a list, a quote, a
/// heading or a note's columns: its first character escaped. (A quote and
/// a heading are already, their `>` and `#` escaped by
/// [escapeMarkdownText].)
String escapeMarkdownLineStart(String text) {
  final ordered = _orderedStart.firstMatch(text);
  if (ordered != null) {
    return '${ordered.group(1)}\\${ordered.group(2)}'
        '${text.substring(ordered.end)}';
  }
  if (text.startsWith('-') || text.startsWith('+')) return '\\$text';
  // A fenced div's fence (#729): `\:::` opens nothing, in Niman or Pandoc.
  if (text.startsWith(':::')) return '\\$text';
  return text;
}

final RegExp _orderedStart = RegExp(r'^(\d{1,9})([.)])');
