/// Finding a mark in the book by its words (#1536).
///
/// A mark names a line and the characters of the paragraph that starts
/// there, and quotes the passage it is. Those two say the same thing unless
/// the book's text changed under the mark: the book was edited on another
/// device that the notes did not follow yet, or the mark was made against an
/// older text. The characters are believed unless the quote contradicts them
/// (`epub_quote_match.dart`: the quote is a line of the user's note, with
/// titles, comments and marks around the passage). Then the characters are
/// not the passage: the quote is looked for in the mark's chapter, and the
/// mark goes where it is when it is there once ([MarkPlacing.found]); when it
/// is not there at all the passage was taken out and the mark is not drawn
/// ([MarkPlacing.lost]), unless something like it is at the mark's place, and
/// then it stays; when it is there more than once nothing says which, and the
/// mark stays where it is today, at its line.
///
/// A mark whose characters are the words it quotes costs one look at its own
/// paragraph, made on another isolate: only the paragraphs marks stand in
/// are read, and the chapter whole only for a mark that does not match.
library;

import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/epub_moves_blocks.dart';
import 'package:niman/src/epub/edit/epub_quote_key.dart';
import 'package:niman/src/epub/edit/epub_quote_match.dart';
import 'package:niman/src/epub/epub_document.dart';
import 'package:niman/src/reading/book_location.dart';

/// What the words of a mark say of where it is, when its characters do not.
enum MarkPlacing {
  /// The words are in the chapter once, there.
  found,

  /// The words are not in the chapter.
  lost,
}

/// Where the words of a mark are: the line of the chapter and the characters
/// of the paragraph there; for a [MarkPlacing.lost] mark, neither.
typedef MarkPlacement = ({
  MarkPlacing placing,
  int line,
  ({int start, int end})? chars,
});

/// A mark to look for: its `id`, the book's `line` and the chapter it is in
/// (from `chapterStart` to `chapterEnd`, the end excluded), its characters and
/// what it quotes.
typedef MarkProbe = ({
  int id,
  int line,
  int chapterStart,
  int chapterEnd,
  int start,
  int end,
  String quote,
});

/// The probes for [marks] of [document]: the ones that name characters and
/// quote a passage, in chapters the book has.
List<MarkProbe> probesFor(EpubDocument document, List<AnnotationMark> marks) {
  final out = <MarkProbe>[];
  for (final (id, mark) in marks.indexed) {
    final place = mark.place;
    final chars = place is EpubLocation ? place.chars : null;
    if (place is! EpubLocation || chars == null || mark.quote.trim().isEmpty) {
      continue;
    }
    final line = document.lineOfLocation(place);
    if (line == null) continue;
    final chapter = document.chapters.lastIndexWhere((c) => c.line <= line);
    if (chapter == -1) continue;
    out.add((
      id: id,
      line: line,
      chapterStart: document.chapters[chapter].line,
      chapterEnd: chapter + 1 < document.chapters.length
          ? document.chapters[chapter + 1].line
          : document.lineCount,
      start: chars.start,
      end: chars.end,
      quote: mark.quote,
    ));
  }
  return out;
}

/// [placeMarks] on another isolate.
Future<Map<int, MarkPlacement>> placeMarksOffUi(
  String markdown,
  List<MarkProbe> probes,
) => runApart(() => placeMarks(markdown, probes));

/// Where the words of each of [probes] are in [markdown], the text of a
/// book; only the marks that are not where they say are in the answer.
Map<int, MarkPlacement> placeMarks(String markdown, List<MarkProbe> probes) {
  final out = <int, MarkPlacement>{};
  final byChapter = <int, List<MarkProbe>>{};
  for (final probe in probes) {
    (byChapter[probe.chapterStart] ??= []).add(probe);
  }
  for (final group in byChapter.values) {
    final first = group.first;
    final chapter = DrawnChapter(
      _lines(markdown, first.chapterStart, first.chapterEnd),
    );
    for (final probe in group) {
      final found = _place(chapter, probe);
      if (found != null) out[probe.id] = found;
    }
  }
  return out;
}

MarkPlacement? _place(DrawnChapter chapter, MarkProbe probe) {
  final key = QuoteKey.of(probe.quote).text;
  if (key.isEmpty) return null;
  final at = chapter.indexAt(probe.line - probe.chapterStart);
  var here = '';
  if (at != -1) {
    final text = chapter[at].text;
    if (probe.start >= 0 &&
        probe.start < probe.end &&
        probe.end <= text.length) {
      here = text.substring(probe.start, probe.end);
      // The characters stand unless the quote contradicts them.
      if (quoteBelieves(here, probe.quote)) return null;
    }
  }
  ({int block, int start, int end})? found;
  for (var i = 0; i < chapter.length; i++) {
    final words = chapter.keyOf(i);
    for (
      var from = words.text.indexOf(key);
      from != -1;
      from = words.text.indexOf(key, from + 1)
    ) {
      // Said twice: nothing says which, and it stays where it is.
      if (found != null) return null;
      found = (
        block: i,
        start: words.rawStart(from),
        end: words.rawEnd(from + key.length),
      );
    }
  }
  // Not there, and not like what is: the passage was taken out. Anything
  // like it where the mark says keeps the mark drawn.
  if (found == null && quoteAlike(here, probe.quote)) return null;
  if (found == null) {
    return (
      placing: MarkPlacing.lost,
      line: probe.line - probe.chapterStart,
      chars: null,
    );
  }
  return (
    placing: MarkPlacing.found,
    line: chapter[found.block].startLine,
    chars: (start: found.start, end: found.end),
  );
}

/// The lines `[from, to)` of [text], one string: the chapter a book's text
/// has there.
String _lines(String text, int from, int to) {
  var start = 0;
  for (var line = 0; line < from; line++) {
    final next = text.indexOf('\n', start);
    if (next == -1) return '';
    start = next + 1;
  }
  var end = start;
  for (var line = from; line < to; line++) {
    final next = text.indexOf('\n', end);
    if (next == -1) return text.substring(start);
    end = next + 1;
  }
  return text.substring(start, end);
}
