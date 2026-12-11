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
String insertableText(String rendered) {
  var text = rendered.replaceAll('\r\n', '\n');
  final block = frontmatterBlock(text);
  if (block != null) {
    final lines = text.split('\n');
    text = lines.sublist(block.endLine + 1).join('\n');
  }
  return text
      .replaceFirst(RegExp(r'^\n+'), '')
      .replaceFirst(RegExp(r'\s+$'), '');
}
