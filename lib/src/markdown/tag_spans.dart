/// Where the inline `#tags` of a note stand in its text (#1459).
///
/// The same reading `noteReferencesOf` makes — the block scan, then the
/// read parser on the blocks that can hold a tag — so a `#tag` inside a code
/// span, a fence or a link destination is no tag here either. What that read
/// keeps is each tag's name; this one keeps where it is, for a rename that
/// has to write the note back with the same bytes everywhere else.
library;

import 'package:niman/src/markdown/app_syntax.dart';
import 'package:niman/src/markdown/block_parser.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/note_references.dart'
    show blockHasInlineText;
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// One inline tag as the note writes it.
typedef TagSpan = ({int start, int end, String name});

/// The inline tags of [text] in document order: `[start, end)` covers the
/// tag with its `#`, and `name` is the tag as written, without it.
List<TagSpan> inlineTagSpansOf(String text) {
  final buffer = SourceBuffer.fromText(text);
  final parser = ReadParser();
  final spans = <TagSpan>[];
  DocumentScope? scope;
  for (final block in BlockScanner(buffer).index.blocks) {
    if (!blockHasInlineText(block.kind)) continue;
    final raw = BlockParser.blockText(block, buffer);
    if (!AppSyntax.mayHoldTag(raw)) continue;
    // The link definitions are read only for a block a link can be in, as
    // the index's own read does.
    parser
        .read(
          block,
          buffer,
          scope: raw.contains('[')
              ? scope ??= DocumentScope.scan(buffer, buffer.revision)
              : DocumentScope.ofLines(buffer, 0, const []),
        )
        .forEachInline((inline) {
          final stack = <InlineNode>[...inline.nodes.reversed];
          while (stack.isNotEmpty) {
            final node = stack.removeLast();
            switch (node) {
              case TagNode(:final name):
                final first = inline.map.positionOf(node.start);
                if (first == null) continue;
                final start = buffer.offsetOfLine(first.line) + first.column;
                // `#` and the name, one stretch of one line.
                spans.add((
                  start: start,
                  end: start + 1 + name.length,
                  name: name,
                ));
              case InlineContainer(:final children):
                stack.addAll(children.reversed);
              default:
                break;
            }
          }
        });
  }
  spans.sort((a, b) => a.start.compareTo(b.start));
  return spans;
}
