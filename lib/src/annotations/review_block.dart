/// A companion note's review (#1524): the first block of its body, the text
/// before the first annotation or highlight, and the same boundary
/// `annotation_mark.dart` finds the marks by.
///
/// Annotating appends at the end of the note, so what the reader wrote above
/// the marks stays above them. Writing the review replaces that block and
/// nothing else: the frontmatter, the marks and the gathered section are the
/// bytes they were. A link to a place of a file written inside the review is
/// an annotation to the note's reading, and ends the block there.
///
/// Pure, over a note whose line endings are `\n`, for an isolate.
library;

import 'package:niman/src/annotations/annotation_gather.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/frontmatter/parser.dart';

/// Where the review of the note [text] is, as offsets into it: from the
/// start of its body to the start of its first mark, or of its gathered
/// section, or to its end when it holds none.
({int start, int end}) reviewRange(String text) {
  final start = _bodyStart(text);
  var end = text.length;
  for (final link in annotationLinksIn(text)) {
    if (link.offset >= start && link.offset < end) end = link.offset;
  }
  for (final region in gatheredRegions(text)) {
    if (region.start >= start && region.start < end) end = region.start;
  }
  return (start: start, end: end);
}

/// The review of the note [text]: its first block, with the blank lines
/// around it taken off; empty for a note that opens on its first mark.
String reviewOf(String text) {
  final range = reviewRange(text);
  return reviewText(text.substring(range.start, range.end));
}

/// [text] with [review] as its first block, in place of the one it has.
///
/// The blank space the block was set in is kept; a block made new, or taken
/// away, is set apart from what follows by one blank line, as an annotation
/// is. A review that says what the note already says leaves it as it is.
String withReview(String text, String review) {
  final range = reviewRange(text);
  final block = text.substring(range.start, range.end);
  final said = reviewText(review);
  if (reviewText(block) == said) return text;
  final rest = text.substring(range.end);
  final String set;
  if (said.isEmpty) {
    set = rest.isEmpty ? '' : '\n';
  } else if (reviewText(block).isEmpty) {
    set = '\n$said\n${rest.isEmpty ? '' : '\n'}';
  } else {
    final lead = block.substring(0, _firstLine(block));
    var trail = block.substring(block.trimRight().length);
    if (rest.isEmpty) {
      if (trail.isEmpty) trail = '\n';
    } else if (!trail.contains('\n\n')) {
      trail = '\n\n';
    }
    set = '$lead$said$trail';
  }
  return '${text.substring(0, range.start)}$set$rest';
}

/// [text] as a note keeps it for a review: without the blank lines before it
/// and the space after it.
String reviewText(String text) => text.substring(_firstLine(text)).trimRight();

/// Where the first line of [text] that holds something starts; its end when
/// every line is blank.
int _firstLine(String text) {
  var at = 0;
  while (at < text.length) {
    var end = text.indexOf('\n', at);
    if (end == -1) end = text.length - 1;
    if (text.substring(at, end + 1).trim().isNotEmpty) return at;
    at = end + 1;
  }
  return text.length;
}

/// Where the body of [text] starts: the line after the frontmatter's closing
/// fence, or the start of a note with none.
int _bodyStart(String text) {
  final block = frontmatterBlock(text);
  if (block == null) return 0;
  var at = 0;
  for (var line = 0; line <= block.endLine; line++) {
    final newline = text.indexOf('\n', at);
    if (newline == -1) return text.length;
    at = newline + 1;
  }
  return at;
}
