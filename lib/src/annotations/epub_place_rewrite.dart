/// The places of a book that a note names, followed after the book's text was
/// edited (#1536): the links, and in a companion the quotes that go with them.
///
/// Pure, over a note whose line endings are `\n` (the text the editor holds;
/// a caller that read a CRLF note puts its endings back). It touches the
/// fragment of a link (`line=` and `chars=`, every other key as it was), and
/// in a companion the passage of the block quote the link closes: nothing
/// else. A comment, a heading, a rating, a verdict, the text of a gathered
/// section around its links and quotes are not read, and a link to another
/// file is not a link to the book.
library;

import 'package:niman/src/annotations/annotation_gather.dart'
    show gatheredRegions;
import 'package:niman/src/annotations/annotation_mark.dart' show quoteAround;
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/edit/epub_bookmark_moves.dart';
import 'package:niman/src/epub/edit/epub_moves.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/markdown/text_escape.dart';
import 'package:niman/src/reading/book_location.dart';

/// A link of a note to a place of some EPUB, before it is known to be the
/// book's.
final class EpubPlaceSpot {
  /// The link over `[start, end)`, its fragment over
  /// `[fragmentStart, fragmentEnd)`.
  const new({
    required this.start,
    required this.end,
    required this.fragmentStart,
    required this.fragmentEnd,
    required this.target,
    required this.markdown,
    required this.place,
    required this.highlight,
    required this.bookmark,
    required this.gathered,
    required this.quote,
    required this.lineStart,
    required this.folded,
  });

  /// Where the link is in the note.
  final int start;

  /// One past the link.
  final int end;

  /// Where its fragment is.
  final int fragmentStart;

  /// One past its fragment.
  final int fragmentEnd;

  /// The file as written, and whether it is a Markdown href.
  final String target;

  /// See [target].
  final bool markdown;

  /// The place it names.
  final EpubLocation place;

  /// Whether it is a highlight's link.
  final bool highlight;

  /// Whether it is a bookmark's link (#1573).
  final bool bookmark;

  /// Whether it is in a gathered section.
  final bool gathered;

  /// The block quote the link closes, as `quoteAround` finds it; null when
  /// the link's line is not a quote's.
  final ({int start, int end, String text})? quote;

  /// Where the link's line starts.
  final int lineStart;

  /// Whether the passage is on the link's own line (`> passage — [[…]]`).
  final bool folded;
}

/// The links of [text] that name a place of a book, in order.
List<EpubPlaceSpot> epubPlaceSpotsIn(String text) {
  final gathered = gatheredRegions(text);
  final out = <EpubPlaceSpot>[];
  for (final link in parseLinks(text)) {
    final source = text.substring(link.start, link.end);
    final String target;
    final String fragment;
    final bool markdown;
    final int hash;
    switch (link) {
      case WikiLink(:final ref):
        final written = ref.fragment;
        if (written == null) continue;
        target = ref.target;
        fragment = written;
        markdown = false;
        final at = source.indexOf('#');
        final found = at == -1 ? -1 : source.indexOf(fragment, at + 1);
        hash = found == -1 ? -1 : found - 1;
      case MarkdownLink(:final href):
        final at = href.indexOf('#');
        if (at == -1) continue;
        target = percentDecoded(href.substring(0, at));
        fragment = href.substring(at + 1);
        markdown = true;
        final from = _destinationOf(source, href);
        hash = from == -1 ? -1 : from + at;
    }
    if (hash == -1 || target.isEmpty) continue;
    if (BookLocation.fromFragment(fragment) case final EpubLocation place) {
      final fragmentStart = link.start + hash + 1;
      final lineStart = link.start == 0
          ? 0
          : text.lastIndexOf('\n', link.start - 1) + 1;
      final quoted = _quoteLine.hasMatch(
        text.substring(
          lineStart,
          text.indexOf('\n', lineStart) == -1
              ? text.length
              : text.indexOf('\n', lineStart),
        ),
      );
      final quote = quoted ? quoteAround(text, link.start) : null;
      final before = text
          .substring(lineStart, link.start)
          .replaceFirst(_marks, '')
          .replaceFirst(_separator, '')
          .trim();
      out.add(
        EpubPlaceSpot(
          start: link.start,
          end: link.end,
          fragmentStart: fragmentStart,
          fragmentEnd: fragmentStart + fragment.length,
          target: target,
          markdown: markdown,
          place: place,
          highlight: _highlight.hasMatch(fragment),
          bookmark: _bookmark.hasMatch(fragment),
          gathered: gathered.any(
            (r) => link.start >= r.start && link.start < r.end,
          ),
          quote: quote,
          lineStart: lineStart,
          folded: quoted && before.isNotEmpty,
        ),
      );
    }
  }
  return out;
}

/// Where [href], the destination of the Markdown link [source], is in it: not
/// where its label says the same words, but after the `](`, past the white
/// space and the `<` of an angled one. -1 when it is nowhere.
int _destinationOf(String source, String href) {
  for (
    var open = source.indexOf('](');
    open != -1;
    open = source.indexOf('](', open + 1)
  ) {
    var at = open + 2;
    while (at < source.length && (source[at] == ' ' || source[at] == '\t')) {
      at++;
    }
    if (at < source.length && source[at] == '<') at++;
    if (source.startsWith(href, at)) return at;
  }
  return -1;
}

/// What following one link did, or would do.
final class EpubPlaceChange {
  /// The link [spot] of a note, moved as [move] says.
  const new(this.spot, this.move);

  /// The link.
  final EpubPlaceSpot spot;

  /// Where its place went.
  final PlaceMove move;
}

/// [text] with the links of the book that [isBook] says, and — when [quotes]
/// — the quotes they close, followed through [movesOf]: the moves of a
/// chapter by its name as the link wrote it, null for one not edited.
///
/// `changes` says what each link of the book did, the ones left alone too.
({String? text, List<EpubPlaceChange> changes}) rewriteEpubPlaces(
  String text, {
  required bool Function(EpubPlaceSpot spot) isBook,
  required ChapterMoves? Function(String chapter) movesOf,
  required bool quotes,
}) {
  final changes = <EpubPlaceChange>[];
  final edits = <(int, int, String)>[];
  for (final spot in epubPlaceSpotsIn(text)) {
    final moves = movesOf(spot.place.chapter);
    if (moves == null || !isBook(spot)) continue;
    // A quote inside a quote has its inner marks in the passage `quoteAround`
    // reads: they are not words.
    final quote = quotes
        ? (spot.quote?.text ?? '')
              .replaceFirst(_nested, '')
              .replaceFirst(_nestedEnd, '')
        : '';
    final move = (quotes && spot.bookmark ? moves.moveBookmark : moves.move)(
      spot.place.line,
      chars: spot.place.chars,
      quote: quote,
    );
    changes.add(EpubPlaceChange(spot, move));
    if (!move.changes) continue;
    edits.add((
      spot.fragmentStart,
      spot.fragmentEnd,
      _fragmentWith(text.substring(spot.fragmentStart, spot.fragmentEnd), move),
    ));
    final words = move.quote;
    if (quotes && words != null && spot.quote != null && quote.isNotEmpty) {
      edits.addAll(_quoteEdits(text, spot, escapeMarkdownText(words)));
    }
  }
  if (edits.isEmpty) return (text: null, changes: changes);
  edits.sort((a, b) => b.$1.compareTo(a.$1));
  var out = text;
  for (final (from, to, written) in edits) {
    out = out.replaceRange(from, to, written);
  }
  return (text: out, changes: changes);
}

/// The edits that put [passage], written, in the quote [spot] closes.
List<(int, int, String)> _quoteEdits(
  String text,
  EpubPlaceSpot spot,
  String passage,
) {
  final region = spot.quote!;
  // The line's own marks, an indent or a nested quote, stay: the quote may be
  // in a list item.
  final prefix = _marks.firstMatch(
    text.substring(spot.lineStart, spot.start),
  )?[0];
  final marks = prefix ?? '> ';
  if (spot.folded) {
    return [(spot.lineStart, spot.start, '$marks$passage — ')];
  }
  return [(region.start, spot.lineStart, '$marks$passage\n')];
}

/// [fragment] with the line and characters [move] says, every other key as
/// it was.
String _fragmentWith(String fragment, PlaceMove move) {
  final out = <String>[];
  var line = false;
  var chars = false;
  for (final part in fragment.split('&')) {
    final key = part.contains('=')
        ? part.substring(0, part.indexOf('=')).trim().toLowerCase()
        : '';
    if (key == 'line') {
      out.add('line=${move.line}');
      line = true;
    } else if (key == 'chars') {
      final now = move.chars;
      if (now != null) out.add('chars=${now.start}-${now.end}');
      chars = true;
    } else {
      out.add(part);
    }
  }
  if (!line && move.line != 0) out.add('line=${move.line}');
  final now = move.chars;
  if (!chars && now != null) out.add('chars=${now.start}-${now.end}');
  return out.join('&');
}

final RegExp _quoteLine = RegExp('^ {0,3}> ?');
final RegExp _nested = RegExp(r'^(?:>\s*)+');
final RegExp _nestedEnd = RegExp(r'(?:\s*>)+$');
final RegExp _marks = RegExp('^ {0,3}(?:> ?)+');
final RegExp _separator = RegExp(r'\s*—\s*$');
final RegExp _highlight = RegExp('(^|&)highlight=', caseSensitive: false);
final RegExp _bookmark = RegExp(r'(^|&)bookmark=1(&|$)', caseSensitive: false);
