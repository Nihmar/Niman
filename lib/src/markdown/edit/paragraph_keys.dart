/// Enter, Backspace and paste as a book's text means them (#1535): in a
/// book a line break inside a paragraph is only a space, so Enter ends the
/// paragraph, and Backspace at the start of one joins it to the one before.
///
/// Off for notes. A chapter's editor turns it on (`SourceBehaviour`).
library;

import 'package:niman/src/editor/list_row.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Whether [text] opens a line with a block of its own: a heading, a quote,
/// a list item, a table row, a fence or a rule.
bool _opensBlock(String text) => _block.hasMatch(text);

final RegExp _block = RegExp(
  r'^\s{0,3}(#{1,6}\s|>|[-*+]\s|\d+[.)]\s|\||```|~~~|---|\*\*\*)',
);

/// The edit Enter makes at `[start, end)` of [buffer] in a paragraph, a
/// heading or a note: a blank line, so the next text is a paragraph of its
/// own — or null, for the editor's own Enter (a list or a quote carried on,
/// an empty line, a line of code).
///
/// With [hard] — Shift+Enter — the break stays inside the paragraph, as the
/// converter writes a `<br/>`: a backslash and the line break.
({int start, int end, String text})? paragraphEnter(
  SourceBuffer buffer,
  int start,
  int end, {
  required bool hard,
}) {
  final line = buffer.lineOf(start);
  final text = buffer.lineAt(line);
  if (ListRow(text).marks.isNotEmpty || ListRow(text).head != null) return null;
  if (_opensBlock(text) && !_isHeading(text)) return null;
  if (text.trim().isEmpty) return null;
  return (start: start, end: end, text: hard ? '\\\n' : '\n\n');
}

bool _isHeading(String text) => RegExp(r'^\s{0,3}#{1,6}\s').hasMatch(text);

/// The range Backspace deletes at [caret] of [buffer] when it is at the
/// start of a paragraph that follows another one after a single blank
/// line: from the end of the paragraph before, so the two are one. Null
/// for the ordinary Backspace.
(int, int)? paragraphJoin(SourceBuffer buffer, int caret) {
  final line = buffer.lineOf(caret);
  if (line < 2 || caret != buffer.offsetOfLine(line)) return null;
  final text = buffer.lineAt(line);
  if (text.trim().isEmpty || _opensBlock(text)) return null;
  if (buffer.lineAt(line - 1).trim().isNotEmpty) return null;
  final before = buffer.lineAt(line - 2);
  if (before.trim().isEmpty) return null;
  final end = buffer.offsetOfLine(line - 2) + buffer.lineLengthAt(line - 2);
  return (end, caret);
}

/// [pasted] as a book's text takes it: paragraphs are told apart by blank
/// lines, and a line break inside one is a space, as Markdown reads it. Text
/// with a block of its own in it (a list, a heading, a table) is left as it
/// is, and so is text of a single line.
String paragraphPaste(String pasted) {
  final text = pasted.replaceAll('\r\n', '\n');
  if (!text.contains('\n')) return text;
  final lines = text.split('\n');
  if (lines.any(_opensBlock)) return text;
  final paragraphs = <String>[];
  final words = <String>[];
  void close() {
    if (words.isEmpty) return;
    paragraphs.add(words.join(' '));
    words.clear();
  }

  for (final line in lines) {
    if (line.trim().isEmpty) {
      close();
    } else {
      words.add(line.trim());
    }
  }
  close();
  return paragraphs.join('\n\n');
}
