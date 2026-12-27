/// How the diagram builder writes a user's text into Mermaid (#1415).
///
/// A label is whatever the user typed, so it is written in the one form the
/// drawing parser reads back unchanged: a character that would end the
/// label early, start a comment or an entity, or be trimmed away is written
/// as an entity (`#quot;`, `#124;`, `#59;`) that [decodeMermaidEntities]
/// turns into the character again. Nothing else is touched, so ordinary
/// text stays readable in the note.
library;

import 'package:niman/src/diagrams/mermaid_lines.dart';

/// An entity as the drawing parser reads it; the same pattern as
/// `mermaid_lines.dart`'s, which keeps its own private.
final RegExp _entity = RegExp(
  r'([&#])(?:#(\d{1,7})|#x([0-9a-fA-F]{1,6})|(\d{1,7})|([a-zA-Z]+));',
);

/// The line break a label carries in Mermaid.
const String _lineBreak = '<br/>';

/// [text] written for a Mermaid label, so that [decodeMermaidEntities] of
/// the written form is [text] again (line breaks aside: they become
/// `<br/>`, or a space when [singleLine]).
///
/// - A quote is `#quot;`, a `;` is `#59;` and a doubled `%` is written with
///   `#37;`, so none ends a statement or starts a comment.
/// - With [pipe] a `|` is `#124;`: an edge's label sits between two.
/// - With [trimmed], for text the parser trims (everything but a quoted
///   flowchart label), the spaces at either end are `#32;` and so are kept.
/// - With [sequence] a `#` is always `#35;`: there it starts a comment.
/// - A control character is its number, and a `&` or `#` that would start
///   an entity of its own is escaped.
String encodeDraftText(
  String text, {
  bool pipe = false,
  bool singleLine = false,
  bool trimmed = true,
  bool sequence = false,
  bool colon = false,
}) {
  final flat = text.replaceAll(
    RegExp(r'\r\n|\r|\n'),
    singleLine ? ' ' : _lineBreak,
  );
  var start = 0;
  var end = flat.length;
  if (trimmed) {
    while (start < end && _isSpace(flat[start])) {
      start++;
    }
    while (end > start && _isSpace(flat[end - 1])) {
      end--;
    }
  }
  final parts = <String>[];
  final sensitive = <bool>[];
  for (var i = 0; i < flat.length; i++) {
    final ch = flat[i];
    final code = flat.codeUnitAt(i);
    String? entity;
    if (ch == '"') {
      entity = '#quot;';
    } else if (ch == ';' ||
        (ch == '|' && pipe) ||
        (ch == '#' && sequence) ||
        (ch == ':' && colon)) {
      entity = '#$code;';
    } else if (ch == '%' && i + 1 < flat.length && flat[i + 1] == '%') {
      entity = '#37;';
    } else if (_isControl(code) || (trimmed && (i < start || i >= end))) {
      entity = '#$code;';
    }
    parts.add(entity ?? ch);
    sensitive.add(entity == null && (ch == '&' || ch == '#'));
  }
  // From the end: a lone `&` or `#` is escaped when what follows it, as
  // written, would read as an entity with it.
  var tail = '';
  for (var i = parts.length - 1; i >= 0; i--) {
    var part = parts[i];
    if (sensitive[i] && _entity.matchAsPrefix(part + tail) != null) {
      part = part == '&' ? '&#38;' : '#35;';
    }
    tail = part + tail;
  }
  return tail;
}

/// [text] as a quoted Mermaid label, `"…"`: the form a flowchart's labels
/// are written in, so brackets, pipes and arrows inside it are text.
String quoteDraftText(String text, {bool pipe = false}) =>
    '"${encodeDraftText(text, pipe: pipe, trimmed: false)}"';

bool _isSpace(String ch) => ch.trim().isEmpty;

/// The characters a line cannot hold as they are: the C0 and C1 controls,
/// and the two Unicode line separators the parser's `.` does not match.
bool _isControl(int code) =>
    code < 0x20 ||
    (code >= 0x7F && code <= 0x9F) ||
    code == 0x2028 ||
    code == 0x2029;
