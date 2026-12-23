/// A file's highlights and annotations gathered into one ordered list
/// (#1474): grouped by chapter or page, each with its passage, its comment
/// and its link back, as Markdown to copy or to keep as a section of the
/// companion note.
///
/// The section is fenced by two comments. What is between them is the
/// gathering, written again when the file is gathered again, and its links
/// are not marks: they go back to marks that are already in the note
/// (`annotationLinksIn` leaves them out).
library;

import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/links/place_link.dart';
import 'package:niman/src/markdown/text_escape.dart';
import 'package:niman/src/reading/book_location.dart';

/// Opens a gathered section of a companion note.
const String gatheredStart = '<!-- niman:gathered -->';

/// Closes it.
const String gatheredEnd = '<!-- /niman:gathered -->';

/// Where the gathered sections of [text] are: from the start of the
/// opening comment to the end of the closing one.
///
/// Only a closed pair is a section. An opening with no closing after it is a
/// stray (the closing comment is easily lost where comments are hidden, as in
/// the live view): it is not a section, so what follows it, the reader's own
/// text and the marks, is not taken for one. A closing pairs with the last
/// opening before it.
List<({int start, int end})> gatheredRegions(String text) {
  final out = <({int start, int end})>[];
  var from = 0;
  while (true) {
    final close = text.indexOf(gatheredEnd, from);
    if (close == -1) return out;
    final start = text.lastIndexOf(gatheredStart, close);
    final end = close + gatheredEnd.length;
    if (start >= from) out.add((start: start, end: end));
    from = end;
  }
}

/// [note] with [section] (a gathering, fenced) in place of the one it has,
/// or at its end when it has none.
String withGatheredSection(String note, String section) {
  final regions = gatheredRegions(note);
  if (regions.isEmpty) {
    final body = note.trimRight();
    return '$body${body.isEmpty ? '' : '\n\n'}$section\n';
  }
  final first = regions.first;
  final before = note.substring(0, first.start);
  return '$before$section${note.substring(first.end)}';
}

/// Where a mark falls in a file's order, and what it is gathered under: the
/// `order` of the chapter or page that holds it among the file's, that
/// group's `title`, and the mark's `position` in the file (a page, a line of
/// the book's text) to order the marks of one group.
typedef GatherGroup = ({int order, String title, int position});

/// Gathers [marks], the highlights and annotations of the file at [path],
/// under [heading], grouped by what [groupOf] says of their place, in the
/// order of the file: the section to copy or to keep ([gatheredStart] to
/// [gatheredEnd]); empty when there is nothing to gather. A bookmark is a
/// place to come back to, not something made of the file: it is left out.
///
/// [unlabelled] names a mark whose link has no name of its own.
String gatherMarks({
  required String path,
  required List<AnnotationMark> marks,
  required GatherGroup Function(BookLocation place) groupOf,
  required LinkType linkType,
  required String heading,
  required String unlabelled,
}) {
  final entries = [
    for (final mark in marks)
      if (!mark.isBookmark) (mark: mark, group: groupOf(mark.place)),
  ]..sort(_inOrder);
  if (entries.isEmpty) return '';
  final out = StringBuffer('$gatheredStart\n\n## ${_line(heading)}\n');
  int? current;
  for (final (:mark, :group) in entries) {
    if (group.order != current) {
      current = group.order;
      out.write('\n### ${_line(group.title)}\n');
    }
    final link = placeLink(
      path: path,
      place: mark.place,
      label: mark.label ?? unlabelled,
      linkType: linkType,
    );
    final passage = mark.passage.replaceAll(_blank, ' ').trim();
    out.write('\n');
    if (passage.isEmpty) {
      out.write('$link\n');
    } else {
      out
        ..write('> ${escapeMarkdownText(passage)}\n')
        ..write('> — $link\n');
    }
    final said = mark.comment.trim();
    if (said.isNotEmpty) out.write('\n$said\n');
  }
  out.write('\n$gatheredEnd');
  return out.toString();
}

int _inOrder(
  ({AnnotationMark mark, GatherGroup group}) a,
  ({AnnotationMark mark, GatherGroup group}) b,
) {
  final byGroup = a.group.order.compareTo(b.group.order);
  if (byGroup != 0) return byGroup;
  if (a.group.position != b.group.position) {
    return a.group.position.compareTo(b.group.position);
  }
  final aChars = _charsOf(a.mark.place);
  final bChars = _charsOf(b.mark.place);
  if (aChars != bChars) return aChars.compareTo(bChars);
  // The order they were written in, where nothing else tells them apart.
  final byNote = a.mark.note.compareTo(b.mark.note);
  return byNote != 0 ? byNote : a.mark.offset.compareTo(b.mark.offset);
}

/// The character [place]'s passage starts at; -1 for a page annotated whole.
int _charsOf(BookLocation place) => switch (place) {
  PdfLocation(:final chars) => chars?.start ?? -1,
  EpubLocation(:final chars) => chars?.start ?? -1,
};

String _line(String text) =>
    escapeMarkdownText(text.replaceAll(_blank, ' ').trim());

final RegExp _blank = RegExp(r'\s+');
