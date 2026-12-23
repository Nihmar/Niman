/// Where a PDF or a book was annotated (#285): a place in it, and the
/// annotation of a companion note that points there.
///
/// Marks are read from the companion notes, never stored: every link in a
/// companion that points at a place of its file is one, found by
/// [annotationLinksIn] and resolved by `CompanionNotes.marksOf`. The
/// annotation opens at its section — the heading above the link, as an
/// annotation is written (`Annotation.toMarkdown`) — or at the link's own
/// line when there is none.
///
/// A highlight (#626) is a link whose fragment names a colour,
/// `highlight=green`: its mark is the quote the link closes, start and
/// end, which is what removing it takes away and what its colour is
/// changed in — no heading is its. A bookmark (#1573) is read the same way,
/// from a link whose fragment says `bookmark=1`, the link's label its name.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/annotations/annotation_gather.dart'
    show gatheredRegions;
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/reading/book_location.dart';

/// What a mark is.
enum AnnotationMarkKind {
  /// A place with something said of it, or a link to one.
  annotation,

  /// A passage in a colour (#626).
  highlight,

  /// A place to come back to (#1573).
  bookmark,
}

/// A place of a file, annotated, highlighted or bookmarked in a note.
@immutable
final class AnnotationMark {
  /// The annotation at [offset] of the note at [note], of [place]; a
  /// highlight's when it has a [highlight] colour, a [bookmark]'s when it
  /// says so.
  const new({
    required this.note,
    required this.offset,
    required this.place,
    this.title,
    this.highlight,
    this.bookmark = false,
    this.end,
    this.quote = '',
    this.label,
    this.passage = '',
    this.comment = '',
  });

  /// The companion note, library-relative.
  final String note;

  /// Where the annotation starts in the note's text.
  final int offset;

  /// The place of the file it annotates.
  final BookLocation place;

  /// The annotation's heading, when it has one.
  final String? title;

  /// A highlight's colour (#626); null for an annotation.
  final HighlightColour? highlight;

  /// Whether it is a bookmark (#1573), its name the [label].
  final bool bookmark;

  /// Where a highlight or a bookmark ends in the note's text: its quote,
  /// from [offset], is what removing it takes away. Null for an annotation.
  final int? end;

  /// The passage the mark quotes, as its quote says it: a highlight's, or an
  /// annotation's when it quotes one; empty for one that quotes none.
  final String quote;

  /// What its link shows, `Dune, p. 34`: the place's name, for a heading
  /// or a link to it.
  final String? label;

  /// The passage the mark quotes, an annotation's too (#1474); empty for a
  /// page or an area annotated whole.
  final String passage;

  /// What an annotation says of its place (#1474, #1485), as the note has it
  /// below the link; empty for a highlight, which says nothing, and for an
  /// annotation with no comment.
  final String comment;

  /// Which of the three it is.
  AnnotationMarkKind get kind => bookmark
      ? AnnotationMarkKind.bookmark
      : highlight != null
      ? AnnotationMarkKind.highlight
      : AnnotationMarkKind.annotation;

  /// Whether this is a highlight rather than an annotation or a bookmark.
  bool get isHighlight => kind == AnnotationMarkKind.highlight;

  /// Whether this is a bookmark: a place to come back to, which says nothing
  /// of the file and is left out of what gathers what the reader made of it.
  bool get isBookmark => kind == AnnotationMarkKind.bookmark;

  @override
  bool operator ==(Object other) =>
      other is AnnotationMark &&
      other.note == note &&
      other.offset == offset &&
      other.place == place &&
      other.title == title &&
      other.highlight == highlight &&
      other.bookmark == bookmark &&
      other.end == end &&
      other.quote == quote &&
      other.label == label &&
      other.passage == passage &&
      other.comment == comment;

  @override
  int get hashCode => Object.hash(
    note,
    offset,
    place,
    title,
    highlight,
    bookmark,
    end,
    quote,
    label,
    passage,
    comment,
  );

  @override
  String toString() =>
      'AnnotationMark($note@$offset${end == null ? '' : '-$end'}, $place'
      '${highlight == null ? '' : ', ${highlight!.id}'}'
      '${bookmark ? ', bookmark' : ''})';
}

/// A link of a note to a place of some file, before it is known to be the
/// file's: its target as written, whether it is a Markdown href (resolved
/// as one), the place, and the annotation it belongs to — or, for a
/// highlight or a bookmark, its colour or that it is one, and the quote it
/// is.
typedef AnnotationLink = ({
  String target,
  bool markdown,
  BookLocation place,
  int offset,
  String? title,
  HighlightColour? highlight,
  bool bookmark,
  int? end,
  String quote,
  String? label,
  String passage,
  String comment,
});

/// The links of [text], a note, that point at a place of a file, each with
/// the annotation it belongs to. Pure, for an isolate: a companion may be
/// long.
///
/// [text] is the note as the editor holds it — its line endings `\n` — since
/// the offsets here are the ones a caret stands at.
List<AnnotationLink> annotationLinksIn(String text) {
  final headings = _headingsIn(text);
  final gathered = gatheredRegions(text);
  final out = <AnnotationLink>[];
  // Where each mark's link is, and how far an annotation's comment may go.
  final starts = <int>[];
  final limits = <int>[];
  var heading = 0;
  for (final link in parseLinks(text)) {
    // The links of a gathered section (#1474) go back to marks that are
    // already there: they are not marks themselves.
    if (gathered.any((r) => link.start >= r.start && link.start < r.end)) {
      continue;
    }
    final String target;
    final String? fragment;
    final bool markdown;
    final String? label;
    switch (link) {
      case WikiLink(:final ref):
        target = ref.target;
        fragment = ref.fragment;
        markdown = false;
        label = ref.alias;
      case MarkdownLink(:final href):
        final hash = href.indexOf('#');
        if (hash == -1) continue;
        target = percentDecoded(href.substring(0, hash));
        fragment = href.substring(hash + 1);
        markdown = true;
        label = link.text.isEmpty ? null : link.text;
    }
    if (target.isEmpty || fragment == null) continue;
    final place = BookLocation.fromFragment(fragment);
    if (place == null) continue;
    while (heading < headings.length &&
        headings[heading].offset <= link.start) {
      heading++;
    }
    final bookmark = _bookmark.hasMatch(fragment);
    final highlight = bookmark ? null : _highlightIn(fragment);
    if (highlight != null || bookmark) {
      final quote = quoteAround(text, link.start);
      out.add((
        target: target,
        markdown: markdown,
        place: place,
        offset: quote.start,
        title: null,
        highlight: highlight,
        bookmark: bookmark,
        end: quote.end,
        quote: quote.text,
        label: label,
        passage: quote.text,
        comment: '',
      ));
      starts.add(link.start);
      limits.add(quote.end);
      continue;
    }
    final section = heading == 0 ? null : headings[heading - 1];
    final lineStart = text.lastIndexOf('\n', link.start) + 1;
    final quote = quoteAround(text, link.start);
    out.add((
      target: target,
      markdown: markdown,
      place: place,
      offset: section?.offset ?? lineStart,
      title: section?.title,
      highlight: null,
      bookmark: false,
      end: null,
      // An annotation's link that closes a quote (`> — [[…]]`, #1485) quotes
      // its passage; one on a line of its own quotes none. What the reader
      // said under it is its comment, read below (`_withComment`).
      quote: _quoteLine.hasMatch(text.substring(lineStart)) ? quote.text : '',
      label: label,
      passage: quote.text,
      comment: '',
    ));
    starts.add(link.start);
    limits.add(
      heading < headings.length ? headings[heading].offset : text.length,
    );
  }
  return [
    for (final (i, link) in out.indexed)
      if (link.end != null)
        link
      else
        _withComment(
          link,
          text,
          quoteAround(text, starts[i]).end,
          // To the next heading, or where the next mark's quote begins (a
          // highlight or a bookmark follows an annotation with no heading of
          // its own), or a gathered section: whichever comes first.
          _commentEnd(text, quoteAround(text, starts[i]).end, [
            limits[i],
            // Only a mark that quotes: a link to a place inside the comment
            // (`see [[Other.pdf#page=1]]`) is part of what was said.
            if (i + 1 < out.length &&
                (out[i + 1].end != null || out[i + 1].quote.isNotEmpty))
              quoteAround(text, starts[i + 1]).start,
            for (final region in gathered) region.start,
          ]),
        ),
  ];
}

/// Where a comment that starts at [from] ends: the first of [stops] after it,
/// else the end of [text].
int _commentEnd(String text, int from, List<int> stops) {
  var end = text.length;
  for (final stop in stops) {
    if (stop >= from && stop < end) end = stop;
  }
  return end;
}

/// [link], an annotation's, with the text of [text] from [from] to [to] as
/// its comment (`Annotation.toMarkdown` writes it under the link).
AnnotationLink _withComment(
  AnnotationLink link,
  String text,
  int from,
  int to,
) => (
  target: link.target,
  markdown: link.markdown,
  place: link.place,
  offset: link.offset,
  title: link.title,
  highlight: link.highlight,
  bookmark: link.bookmark,
  end: link.end,
  quote: link.quote,
  label: link.label,
  passage: link.passage,
  comment: from >= to ? '' : text.substring(from, to).trim(),
);

/// The colour a link's [fragment] gives its highlight, `highlight=green`;
/// null when it is an annotation's.
HighlightColour? _highlightIn(String fragment) {
  for (final pair in fragment.split('&')) {
    final equals = pair.indexOf('=');
    if (equals <= 0) continue;
    if (pair.substring(0, equals).trim().toLowerCase() != 'highlight') {
      continue;
    }
    return HighlightColour.fromId(pair.substring(equals + 1));
  }
  return null;
}

/// The key that makes a link a bookmark's.
final RegExp _bookmark = RegExp(
  r'(?:^|&)\s*bookmark\s*=\s*1\s*(?:&|$)',
  caseSensitive: false,
);

/// The quote the link at [at] closes: the run of `>` lines around
/// it, from the start of its first line to past the end of its last, and
/// the passage they quote — the link's own line left out, the escapes
/// `Annotation.toMarkdown` wrote undone. A link on a line of its own is its
/// own quote.
({int start, int end, String text}) quoteAround(String text, int at) {
  int lineStartAt(int offset) =>
      offset == 0 ? 0 : text.lastIndexOf('\n', offset - 1) + 1;
  int lineEndAt(int offset) {
    final newline = text.indexOf('\n', offset);
    return newline == -1 ? text.length : newline + 1;
  }

  bool quoted(int start) =>
      _quoteLine.hasMatch(text.substring(start, lineEndAt(start)));

  final linkLine = lineStartAt(at);
  var start = linkLine;
  var end = lineEndAt(linkLine);
  if (quoted(linkLine)) {
    while (start > 0 && quoted(lineStartAt(start - 1))) {
      start = lineStartAt(start - 1);
    }
    while (end < text.length && quoted(end)) {
      end = lineEndAt(end);
    }
  }
  final passage = <String>[];
  for (var line = start; line < end; line = lineEndAt(line)) {
    if (line == linkLine) {
      // A link the tidying folded into its quote (`> passage — [[…]]`,
      // #1183): the passage is what the line holds before the link, the
      // separator `Annotation.toMarkdown` puts there taken off.
      final before = text
          .substring(line, at)
          .replaceFirst(_quoteLine, '')
          .trimRight();
      final passageText = before.replaceFirst(_linkBackSeparator, '').trim();
      if (passageText.isNotEmpty) passage.add(passageText);
      continue;
    }
    final content = text
        .substring(line, lineEndAt(line))
        .replaceFirst(_quoteLine, '')
        .trim();
    if (content.isNotEmpty) passage.add(content);
  }
  return (
    start: start,
    end: end,
    text: passage.join(' ').replaceAllMapped(_escaped, (m) => m[1]!),
  );
}

/// A block quote's line, and the marker it opens with.
final RegExp _quoteLine = RegExp('^ {0,3}> ?');

/// The `—` that sets an annotation's link apart from the passage it quotes,
/// as the tidying leaves it when it folds the two onto one line (#1183).
final RegExp _linkBackSeparator = RegExp(r'\s*—\s*$');

/// A Markdown escape: a backslash before a punctuation mark.
final RegExp _escaped = RegExp(r'\\([!-/:-@\[-`{-~])');

/// The headings of [text], each with the offset it starts at, as the note's
/// own outline reads them (`outlineOfBlocks` over the block scan): a `#` line
/// inside a code fence, a formula or the frontmatter is not a heading, and
/// the scan is the answer the outline and the colouring share.
///
/// A regex over the raw text answered a different question — every `#` line
/// where no fence or formula opened one — so a fenced `#` became a mark's
/// heading and its offset, which the outline disagreed with (#374).
List<({int offset, String title})> _headingsIn(String text) {
  final buffer = SourceBuffer.fromText(text);
  return [
    for (final heading in outlineOfBlocks(
      BlockScanner(buffer).index,
      buffer.lineAt,
    ))
      (offset: buffer.offsetOfLine(heading.line), title: heading.text),
  ];
}
