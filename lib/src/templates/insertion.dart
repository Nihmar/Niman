/// What a template writes into a note that already exists (#1466).
library;

import 'package:niman/src/frontmatter/parser.dart';

/// [rendered], a filled-in template, as the text that goes in at the caret of
/// the open note: its body, with no properties.
///
/// A template's leading frontmatter block is about the note it makes — the
/// tags and the fields that merge into it, the `niman:` directives that name
/// and place it — and the note it is inserted into has its own: the block,
/// and the blank line after it, are left out. The lines at the edges go too,
/// so the insert starts and ends on its own text.
String insertableText(String rendered) => insertable(rendered).text;

/// [insertableText], and where the caret goes in it: [caret], the offset of
/// the template's `{{cursor}}` in [rendered], moved by what is left out. Null
/// when there was none, or it stood in the properties that are left out.
({String text, int? caret}) insertable(String rendered, {int? caret}) {
  // The caret travels as a character no template holds, so every trim below
  // moves it without being counted.
  const mark = '\u0000';
  final at = caret == null ? null : caret.clamp(0, rendered.length);
  var text = at == null ? rendered : rendered.replaceRange(at, at, mark);
  text = text.replaceAll('\r\n', '\n');
  final block = frontmatterBlock(text);
  if (block != null) {
    text = text.split('\n').sublist(block.endLine + 1).join('\n');
  }
  text = text.replaceFirst(RegExp(r'^\n+'), '');
  final found = text.indexOf(mark);
  text = text.replaceFirst(mark, '').replaceFirst(RegExp(r'\s+$'), '');
  if (at == null || found < 0) return (text: text, caret: null);
  return (text: text, caret: found > text.length ? text.length : found);
}

/// Where the caret stands once [text] is written at it: the line and column,
/// counted from 1, `{{cursor}}` asks for, given where the caret [endLine] and
/// [endColumn] was left after the text — its end. [caret] is the offset in
/// [text]. A text of several lines is written on lines of its own, so its
/// first line starts at column 1.
({int line, int column}) caretAfterInsert(
  String text,
  int caret, {
  required int endLine,
  required int endColumn,
}) {
  final suffix = text.substring(caret);
  final back = '\n'.allMatches(suffix).length;
  if (back == 0) return (line: endLine, column: endColumn - suffix.length);
  final lineStart = text.lastIndexOf('\n', caret - 1) + 1;
  return (line: endLine - back, column: caret - lineStart + 1);
}
