/// A note's name written in another note without a link (#1461).
///
/// "Links to this note" lists who links here; this finds who only *says* the
/// name. A mention is the note's file name, its frontmatter `title:` or one
/// of its aliases, written as whole words in running text — what the note
/// draws as text, read by the same engine as everything else: not inside a
/// link, an embed, a code span, a fence, a formula or the frontmatter.
///
/// One text in, positions out; no index and no I/O. The candidates come from
/// the full-text index (`UnlinkedMentionReader`), and a note is read to
/// confirm one.
library;

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/links/mentions.dart' show contextAround;
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/inline_walk.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/whiteboard/whiteboard_written.dart';

/// The shortest name that counts as one: a note called `A` or `of` would be
/// mentioned by every other note. A name with CJK characters counts from two:
/// two characters are a word there (#1509).
const int unlinkedNameLength = 3;

/// Where a note's name is written in running text: `[start, end)` of the
/// words as the note writes them.
typedef NameSpot = ({int start, int end});

/// Where in [text] one of [names] is written as whole words, in running text
/// and in no link, in document order.
///
/// A name matches whatever its case, and the longest of the names that start
/// at one place wins (`Project Alpha` over `Project`). Words are whole: a
/// letter, a digit or `_` on either side is no boundary — except next to a
/// CJK character of the name, which is written with no space around it, so
/// that the name is found inside a sentence (#1509).
List<NameSpot> nameSpotsIn(String text, Iterable<String> names) {
  final pattern = _patternOf(names);
  if (pattern == null) return const [];
  final buffer = SourceBuffer.fromText(text);
  final spots = <NameSpot>[];
  forEachNoteInline(buffer, pattern.hasMatch, (inline) {
    final stack = <InlineNode>[...inline.nodes.reversed];
    while (stack.isNotEmpty) {
      final node = stack.removeLast();
      switch (node) {
        case TextNode(:final text):
          for (final match in pattern.allMatches(text)) {
            final first = inline.map.positionOf(node.start + match.start);
            if (first == null) continue;
            final start = buffer.offsetOfLine(first.line) + first.column;
            final end = start + match.end - match.start;
            // Only where the text is the note's, character for character: an
            // escape or an entity reads as something else than it is written.
            if (end <= buffer.length &&
                buffer.substring(start, end).toLowerCase() ==
                    match[0]!.toLowerCase()) {
              spots.add((start: start, end: end));
            }
          }
        // What a link, an image, a wikilink or a code span holds is not
        // running text: no name in it is a mention.
        case LinkNode() || ImageNode():
          break;
        case InlineContainer(:final children):
          stack.addAll(children.reversed);
        default:
          break;
      }
    }
  });
  spots.sort((a, b) => a.start.compareTo(b.start));
  return spots;
}

/// The names that count of [names]: long enough, each once, the longest
/// first.
List<String> countedNames(Iterable<String> names) {
  final seen = <String>{};
  final kept = <String>[];
  for (final name in names) {
    final trimmed = name.trim();
    if (trimmed.length < (hasCjk(trimmed) ? 2 : unlinkedNameLength)) continue;
    if (seen.add(trimmed.toLowerCase())) kept.add(trimmed);
  }
  return kept..sort((a, b) => b.length.compareTo(a.length));
}

RegExp? _patternOf(Iterable<String> names) {
  final kept = countedNames(names);
  if (kept.isEmpty) return null;
  // Whitespace inside a name is any whitespace in the text.
  String words(String name) =>
      name.split(RegExp(r'\s+')).map(RegExp.escape).join(r'\s+');
  // A boundary is asked of a name only where it starts or ends in a letter of
  // a script written with spaces; the alternatives with and without one are
  // joined, each with its own.
  String alternative(String name) {
    final start = isCjkRune(name.runes.first) ? '' : r'(?<![\p{L}\p{N}_])';
    final end = isCjkRune(name.runes.last) ? '' : r'(?![\p{L}\p{N}_])';
    return '$start(?:${words(name)})$end';
  }

  return RegExp(
    [for (final name in kept) alternative(name)].join('|'),
    unicode: true,
    caseSensitive: false,
  );
}

/// The line of the first mention of [names] in [text], cleaned for a row
/// ([contextAround]); null when none is written.
String? firstUnlinkedContext(String text, Iterable<String> names) {
  final spots = nameSpotsIn(text, names);
  if (spots.isEmpty) return null;
  return contextAround(text, spots.first.start, spots.first.end);
}

/// [text] with its first mention of [names] turned into a wikilink to
/// [target] (what `[[…]]` names the note alone); null when none is written.
///
/// The words stay as the note wrote them: a mention that is the target
/// itself becomes `[[Name]]`, any other (another case, an alias, a title)
/// `[[Target|words]]`.
String? linkFirstMention(String text, Iterable<String> names, String target) {
  for (final spot in nameSpotsIn(text, names)) {
    final written = text.substring(spot.start, spot.end);
    // A link cannot hold these in its words.
    if (_unlinkable.hasMatch(written)) continue;
    if (written != target && _inTableRow(text, spot.start)) continue;
    final link = written == target ? '[[$target]]' : '[[$target|$written]]';
    return text.replaceRange(spot.start, spot.end, link);
  }
  return null;
}

/// Whether the line holding [at] is a table row, where an alias's `|` would
/// end the cell.
bool _inTableRow(String text, int at) {
  final start = at <= 0 ? 0 : text.lastIndexOf('\n', at - 1) + 1;
  return text.substring(start, at).trimLeft().startsWith('|');
}

final RegExp _unlinkable = RegExp(r'[\[\]|#^\n]');

/// [linkFirstMention] in the [text] of the note or whiteboard at [path], the
/// first card of it that has one, on a background isolate: reading a note's
/// inline text is work the UI isolate does not do (#1461).
Future<String?> linkFirstMentionOffIsolate(
  String path,
  String text,
  List<String> names,
  String target,
) => runApart(() {
  String? link(String text) => linkFirstMention(text, names, target);
  return isWhiteboardPath(path)
      ? changeWhiteboardWritten(text, link, cardsOnly: true, once: true)
      : link(text);
});
