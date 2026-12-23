/// A book's readable text as the find searches it (#1498): the text of every
/// heading, paragraph, list item and quote, in reading order, each with the
/// line of the book it opens on.
///
/// It is the text the read view lays out (the blocks' inline text, not the
/// Markdown's markup), so a hit's characters are the ones the view marks. It
/// is read once per book, off the UI isolate (`indexBook`), and searched
/// again for every query (`findInBook`).
library;

import 'dart:isolate';
import 'dart:typed_data';

import 'package:niman/src/epub/read_aloud_text.dart';
import 'package:niman/src/markdown/background_scan.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The paragraphs of a book, in one string.
///
/// One string and three typed lists, not a list of strings: the index is
/// handed from isolate to isolate with each query, and a few large objects
/// cost far less to hand over than tens of thousands of small ones.
final class BookText {
  /// The paragraphs [text] holds, joined with a line break: paragraph `i`
  /// starts at `starts[i]`, opens on line `lines[i]` of the book, and is
  /// the block's whole text when `alone[i]` is 1.
  const new({
    required this.text,
    required this.starts,
    required this.lines,
    required this.alone,
  });

  /// The paragraphs, joined with a line break.
  final String text;

  /// Where each paragraph starts in [text].
  final Int32List starts;

  /// The line of the book each paragraph's block opens on.
  final Int32List lines;

  /// Whether each paragraph is the whole of its block (1), so its characters
  /// are the block's own and a hit can be marked exactly; 0 for the leaf of a
  /// list or a quote, which is marked as the block.
  final Uint8List alone;

  /// How many paragraphs there are.
  int get count => lines.length;

  /// Where paragraph [index] ends in [text].
  int endOf(int index) =>
      index + 1 < count ? starts[index + 1] - 1 : text.length;

  /// Paragraph [index].
  String paragraph(int index) => text.substring(starts[index], endOf(index));

  /// Every paragraph, in order.
  List<String> get paragraphs => [for (var i = 0; i < count; i++) paragraph(i)];
}

/// Reads [markdown], a book's text, into its paragraphs, here; without
/// [footnotes], the ones of its footnotes are left out.
BookText buildBookText(String markdown, {bool footnotes = true}) {
  final buffer = SourceBuffer.fromText(markdown);
  final scan = DocumentScan.of(buffer);
  final parser = ReadParser()..scope = scan.scope;
  final text = StringBuffer();
  final starts = <int>[];
  final lines = <int>[];
  final alone = <int>[];
  var length = 0;
  for (final block in scan.blocks) {
    if (!footnotes && block.footnote != 0) continue;
    for (final leaf in readableLeaves(parser.of(block, buffer))) {
      if (starts.isNotEmpty) {
        text.write('\n');
        length++;
      }
      starts.add(length);
      lines.add(block.startLine);
      alone.add(leaf.alone ? 1 : 0);
      text.write(leaf.text);
      length += leaf.text.length;
    }
  }
  return BookText(
    text: text.toString(),
    starts: Int32List.fromList(starts),
    lines: Int32List.fromList(lines),
    alone: Uint8List.fromList(alone),
  );
}

/// Reads [markdown] into a [BookText] on an isolate.
Future<BookText> indexBook(String markdown) =>
    Isolate.run(() => buildBookText(markdown));
