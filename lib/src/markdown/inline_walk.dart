/// Walking a note's inline texts the way the unified engine reads them.
///
/// The block scan says which blocks have inline text at all (never a fence, a
/// formula, the frontmatter or an HTML block); the read parser reads those as
/// the read view does. A reader that looks for something in running text — a
/// `#tag` to rename (#1459), a note's name written without a link (#1461) —
/// asks the same engine, so a code span, a fence or a link address is none of
/// what it looks for, as the note draws them.
library;

import 'package:niman/src/markdown/block_parser.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/note_references.dart'
    show blockHasInlineText;
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// Calls [visit] with each piece of inline text of the note in [buffer], in
/// order, for the blocks whose raw text [wants] — a cheap test that spares
/// parsing a block that cannot hold what is looked for.
///
/// The note's link definitions are read only for a block with a `[`, as the
/// index's own read does.
void forEachNoteInline(
  SourceBuffer buffer,
  bool Function(String raw) wants,
  void Function(ReadInline inline) visit,
) {
  final parser = ReadParser();
  DocumentScope? scope;
  for (final block in BlockScanner(buffer).index.blocks) {
    if (!blockHasInlineText(block.kind)) continue;
    final raw = BlockParser.blockText(block, buffer);
    if (!wants(raw)) continue;
    parser
        .read(
          block,
          buffer,
          scope: raw.contains('[')
              ? scope ??= DocumentScope.scan(buffer, buffer.revision)
              : DocumentScope.ofLines(buffer, 0, const []),
        )
        .forEachInline(visit);
  }
}
